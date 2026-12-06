# Builds the AddressPrinter installer end to end.
#
#   1. Publish a self-contained single-file AddressPrinter.exe (win-x64).
#   2. Sign it with the Certum SimplySign cloud cert via ssign.exe.
#   3. Compile the Inno Setup installer around it.
#   4. Setup.exe and the uninstaller are signed BY ISCC during compile.
#
# Usage:
#   .\build_installer.ps1                 # full build, signed
#   .\build_installer.ps1 -SkipSign       # unsigned (quick local test)
#   .\build_installer.ps1 -SkipPublish    # reuse the payload from a previous run
#
# The version comes from <Version> in AddressPrinter.csproj; nothing is hard-coded here.
#
# Signing:
#   Signing is the DEFAULT. A release built without arguments must never come out
#   unsigned by accident. Use -SkipSign for local tests.
#
#   Credentials and paths come from a local, git-ignored vars.conf next to this
#   script (see vars.conf.example). vars.conf points at the Certum codesigning
#   folder, which holds ssign.exe and the TOTP seed otpauthuri.txt. Never commit
#   vars.conf; it holds secrets. Pass -VarsFile to use a different location.
#
#   Signing runs through ssign.exe, which authenticates with CERTUM_EMAIL + a TOTP
#   seed and embeds the full chain plus an RFC3161 timestamp itself -- so no
#   signtool flags are involved anywhere.
#
#   Setup.exe and the embedded uninstaller are signed BY ISCC while the installer
#   is compiled, via the SignTool= directive the .iss enables under /DSignSetup --
#   the only way the uninstaller gets signed at all (Setup.exe embeds it, so
#   signing afterwards cannot reach it).

[CmdletBinding()]
param(
    [switch]$SkipSign,
    [switch]$SkipPublish,
    [string]$VarsFile
)

$ErrorActionPreference = 'Stop'

# Use Win32 CommandLineToArgvW quoting when invoking native exes. PS 7.3+ in
# "Windows" mode mangles args that contain spaces + embedded double-quotes
# (which the ISCC sign-tool template does), splitting /Ssigntool=... mid-string
# before it ever reaches ISCC. "Standard" preserves the array element verbatim.
$PSNativeCommandArgumentPassing = 'Standard'

$here = $PSScriptRoot
$repo = Split-Path $here -Parent
$csproj = Join-Path $repo 'AddressPrinter.csproj'
$payloadDir = Join-Path $here 'payload'

# --- 0. resolve signing up front ---------------------------------------------
# Checked BEFORE the publish so a misconfigured host fails in a second rather
# than after a self-contained publish. -SkipSign skips this entirely.
$ssign = $null
$seedFile = $null
if (-not $SkipSign) {
    if (-not $VarsFile) { $VarsFile = Join-Path $here 'vars.conf' }
    if (-not (Test-Path -LiteralPath $VarsFile)) {
        throw "Signing is on but $VarsFile was not found. Copy vars.conf.example to vars.conf and fill it in, or pass -SkipSign for an unsigned local build."
    }

    $vars = @{}
    foreach ($line in Get-Content -LiteralPath $VarsFile) {
        $t = $line.Trim()
        if (-not $t -or $t.StartsWith('#')) { continue }
        $i = $t.IndexOf('=')
        if ($i -lt 1) { continue }
        $vars[$t.Substring(0, $i).Trim()] = $t.Substring($i + 1).Trim()
    }

    $signRoot = $vars['SignRoot']
    $certumEmail = $vars['CertumEmail']
    if (-not $signRoot)    { throw "SignRoot is missing in $VarsFile." }
    if (-not $certumEmail) { throw "CertumEmail is missing in $VarsFile." }

    $ssign    = Join-Path $signRoot 'ssign.exe'
    $seedFile = Join-Path $signRoot 'otpauthuri.txt'
    if (-not (Test-Path -LiteralPath $ssign))    { throw "ssign.exe not found ($ssign)." }
    if (-not (Test-Path -LiteralPath $seedFile)) { throw "otpauthuri.txt not found ($seedFile)." }

    # ssign reads both itself. CERTUM_OTP is the TOTP seed (base32 or the full
    # otpauth:// URI), from which ssign derives the current 6-digit code on
    # every run -- so nothing time-sensitive is cached here.
    $env:CERTUM_EMAIL = $certumEmail
    $env:CERTUM_OTP   = (Get-Content -LiteralPath $seedFile -Raw).Trim()

    # ssign.exe path for sign-otp-wait.ps1 (used directly and by ISCC as SignTool).
    $env:SSIGN_EXE = $ssign
}

function Invoke-CertumSign {
    # Sign a single PE, going through sign-otp-wait.ps1 so the call lands in a
    # fresh TOTP window (Certum rejects a code reused inside one 30s window).
    param([Parameter(Mandatory)][string]$Path)

    $wrapper = Join-Path $PSScriptRoot 'sign-otp-wait.ps1'
    if (-not (Test-Path -LiteralPath $wrapper)) { throw "Signing wrapper not found ($wrapper)." }

    & powershell -NoProfile -ExecutionPolicy Bypass -File $wrapper $Path
    if ($LASTEXITCODE -ne 0) { throw "Signing failed on $Path (exit $LASTEXITCODE)." }
}

function Find-ISCC {
    $candidates = @(
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
    )
    foreach ($c in $candidates) { if (Test-Path $c) { return $c } }
    throw "ISCC.exe not found. Install Inno Setup 6."
}

# --- version from the csproj -------------------------------------------------
[xml]$xml = Get-Content $csproj
$version = ($xml.Project.PropertyGroup.Version | Where-Object { $_ } | Select-Object -First 1).Trim()
if (-not $version) { throw "No <Version> in $csproj" }

# Numeric quad for VersionInfoVersion: drop any -rc / -beta suffix, pad to x.y.z.0.
$numeric = ($version -split '-')[0]
while (($numeric -split '\.').Count -lt 4) { $numeric += '.0' }

Write-Host "AddressPrinter installer" -ForegroundColor Cyan
Write-Host "  display version: $version"
Write-Host "  numeric version: $numeric"

# --- 1. publish --------------------------------------------------------------
if (-not $SkipPublish) {
    Get-Process AddressPrinter -ErrorAction SilentlyContinue | Stop-Process -Force
    if (Test-Path $payloadDir) { Remove-Item $payloadDir -Recurse -Force }

    Write-Host "Publishing self-contained single-file exe..." -ForegroundColor Cyan
    # DebugType=none keeps the .pdb out of the release: it would otherwise embed
    # absolute source paths and ship inside the installer.
    dotnet publish $csproj -c Release -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:DebugType=none -r win-x64 --self-contained true -o $payloadDir --nologo
    if ($LASTEXITCODE -ne 0) { throw "dotnet publish failed" }
}

# Belt and braces: never ship a .pdb even if publish emitted one.
Get-ChildItem -Path $payloadDir -Filter '*.pdb' -ErrorAction SilentlyContinue | Remove-Item -Force

$payloadExe = Join-Path $payloadDir 'AddressPrinter.exe'
if (-not (Test-Path $payloadExe)) { throw "Payload missing: $payloadExe" }

# --- 2. sign the exe ---------------------------------------------------------
if (-not $SkipSign) {
    Write-Host "Signing AddressPrinter.exe..." -ForegroundColor Cyan
    Invoke-CertumSign -Path $payloadExe
}

# --- 3. compile the installer ------------------------------------------------
# Setup.exe and the uninstaller are signed BY ISCC, via the SignTool= directive
# the .iss enables under /DSignSetup. Signing them here afterwards is not an
# option: Setup.exe embeds the uninstaller, so the uninstaller has to be signed
# while the installer is being built.
$iscc = Find-ISCC
Write-Host "Compiling installer with $iscc" -ForegroundColor Cyan

$isccArgs = @("/DMyAppVersion=$version", "/DMyAppNumericVersion=$numeric", (Join-Path $here 'AddressPrinter.iss'))
if (-not $SkipSign) {
    # ISCC signs the uninstaller and Setup.exe during compile. Each goes through
    # sign-otp-wait.ps1 so every login gets its own TOTP window. Use ISCC's `$q`
    # token for ALL quote marks -- PowerShell's native-cmd parser otherwise splits
    # the /Ssigntool= arg in half wherever a `"` is embedded, and ISCC then reads
    # the remainder as a second script filename.
    $wrapper = Join-Path $here 'sign-otp-wait.ps1'
    $psExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $signCmd = "`$q$psExe`$q -NoProfile -ExecutionPolicy Bypass -File `$q$wrapper`$q `$f"
    $isccArgs = @("/Ssigntool=$signCmd", "/DSignSetup") + $isccArgs
}

& $iscc @isccArgs
if ($LASTEXITCODE -ne 0) { throw "ISCC failed" }

$installer = Join-Path $here "output\AddressPrinter-Setup-$version.exe"
if (-not (Test-Path $installer)) { throw "Installer not produced: $installer" }

Write-Host ""
Write-Host "Done: $installer" -ForegroundColor Green
Get-Item $installer | ForEach-Object { "  {0:N1} MB" -f ($_.Length / 1MB) }
