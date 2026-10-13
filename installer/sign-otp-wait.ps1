# Signs a single file with ssign.exe, waiting for a fresh TOTP window first.
#
# Certum SimplySign rejects a 6-digit code that was already used within the same
# 30-second TOTP window: a second login inside the same window fails with
# "no authorization code after login". The installer build signs several files
# (payload exe, uninstaller, Setup.exe), so each call must land in its own window.
#
# This wrapper is used both directly by build_installer.ps1 and as Inno Setup's
# SignTool command (via /Ssigntool=). ssign.exe and the credentials come from the
# environment (SSIGN_EXE, CERTUM_EMAIL, CERTUM_OTP), set by build_installer.ps1.

[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [string]$Path
)

$ErrorActionPreference = 'Stop'

$ssign = $env:SSIGN_EXE
if (-not $ssign) { throw 'SSIGN_EXE is not set.' }
if (-not (Test-Path -LiteralPath $ssign)) { throw "ssign.exe not found ($ssign)." }

function Get-TotpSlot {
    [Math]::Floor([DateTimeOffset]::UtcNow.ToUnixTimeSeconds() / 30)
}

$slot = Get-TotpSlot
$deadline = (Get-Date).AddSeconds(60)
while ((Get-TotpSlot) -eq $slot -and (Get-Date) -lt $deadline) {
    Start-Sleep -Milliseconds 400
}

& $ssign $Path
exit $LASTEXITCODE
