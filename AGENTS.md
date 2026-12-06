# AddressPrinter — Project Instructions

Applies to every change in this repository (code, build, tests, commit).
Read the binding rules below before any tool call.

## Project

- **Purpose:** Prints address, sender and `#PORTO` labels on a thermal label printer.
- **Target hardware:** Phomemo M220 (USB, 203 DPI) — tested exclusively with this model.
  Other printers/models are not guaranteed to be supported.
- **Status:** Active (version 1.0.0)
- **License:** MIT (see `LICENSE`)
- **Repo:** https://github.com/slohmaier/AddressPrinter (public)

## Technology

- **Language:** C# (Nullable + ImplicitUsings enabled)
- **Framework:** .NET 10, `net10.0-windows`, **WPF** (XAML, `UseWPF=true`)
- **Dependencies:** None (no external NuGet packages)
- **Target platform:** Windows 10 (Build 1903+) / Windows 11 (dark title bar)

## Build & Run

No SCons — **`dotnet` is the build system** (SDK-style project, `AddressPrinter.csproj`).

```powershell
dotnet build -c Debug
dotnet run
dotnet build -c Release   # Release build
```

- Output: `bin\Debug\net10.0-windows\AddressPrinter.exe`
- Toolchain pin: **.NET 10 SDK** (required for building only; runtime ships with Windows/.NET)
- **Installer:** `installer\build_installer.ps1` publishes a self-contained single-file exe
  (win-x64), signs it, and compiles `installer\AddressPrinter.iss` with Inno Setup 6.
  Signing is the default (Certum SimplySign via `ssign.exe`); pass `-SkipSign` for an
  unsigned local build. Signing paths/credentials come from a git-ignored
  `installer\vars.conf` (committed template: `installer\vars.conf.example`).

## 🔒 IRON RULES

1. **Never commit build artifacts.** `bin/` and `obj/` are excluded via `.gitignore` —
   no `git add -f bin obj`, no checking in `*.dll`/`*.exe`/`*.pdb`/generated
   `*.g.cs`/`*.baml`. Always keep the working tree clean.
2. **Keep localization complete.** New UI strings must be added to **all 8** language
   files (`Resources/Strings.*.xaml`): `de`, `en`, `es`, `fr`, `it`, `ja`, `nl`, `pt`.
   A missing language is a bug.
3. **The icon source is `Resources/appicon.svg`.** `app.ico` is generated from it via
   `Resources/gen_icon.py` (build target `GenerateIcon`, requires Pillow + skia-python).
   `app.ico` is committed and serves as fallback — only ever edit the SVG, never
   circumvent the build step or generate `app.ico` by hand.
4. **Never commit signing secrets or personal paths.** `installer/vars.conf` is
   git-ignored and points at the Certum seed folder; only `vars.conf.example`
   (placeholders) belongs in the repo. No cert paths, account e-mails or TOTP
   seeds in any committed file.
5. **This repository is public — no internal or personal information.** Never put
   names or paths of internal repositories, names of other not-yet-public products,
   personal machine paths, user names, hosts, share names, agent/tooling names or
   private workflows into files, code comments, commit messages, tag messages,
   release notes or screenshots. Write in terms of this product instead ("an earlier
   app in the family", "a local signing helper"). The public author name, this repo's
   URL and the MIT licence are fine. Check before every commit and every push; if a
   leak already reached a public branch, a follow-up commit is not enough - the
   history has to be rewritten, which needs Stefan's explicit approval.

## Conventions

- **Localization:** `Localization.cs` loads `Resources/Strings.*.xaml` depending on the
  language setting; keep keys in sync across all 8 files (see IRON RULE 2).
- **Settings:** live outside the repo in `%APPDATA%\AddressPrinter\`
  (`settings.json` – printer, sender, label size, theme, language;
  `addressbook.json` – saved recipients). Never commit them to the repo.
- **Print stack:** `PrintService.cs` encapsulates printing (WPF print pipeline to the
  Phomemo driver). Changes to the layout/envelope must be validated against the M220
  (label sizes are configurable in mm).
- **Commits:** Small and meaningful, in English. No artifacts or IDE/tool files
  (`.vs/`, `.idea/`, `*.user`).

## Definition of Done

1. `dotnet build -c Debug` and `-c Release` succeed without errors.
2. New/changed strings exist in all 8 language files.
3. `git status` shows only intended source changes (no `bin/`/`obj/` entries,
   not even untracked).