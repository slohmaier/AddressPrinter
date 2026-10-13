# Changelog

Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-10-13

First stable release.

### Added
- Print `#PORTO` – the large headline with a DHL mobile-stamp code underneath.
- Print sender – the sender address configured in the settings.
- Print address – dialog for name, street, postal code/city and an optional country;
  "Print & Save" stores the recipient in the address book.
- Address book – list, print and delete recurring recipients.
- Configurable label size (width and height in mm); the layout adapts automatically.
- Light, dark or system theme, including a dark title bar on Windows 11.
- Localisation into 8 languages: English, German, Spanish, French, Italian, Japanese,
  Dutch, Portuguese.

### Packaging
- Self-contained single-file build (win-x64, no .NET runtime required).
- Inno Setup installer with a Start Menu entry, an optional desktop icon and a clean
  uninstall; a portable single-file exe is shipped alongside it.
- Both the exe and the installer are Authenticode-signed (Certum SimplySign).

### Fixed
- The Settings window no longer clips the "Label size" group and the Save/Cancel buttons;
  its content now scrolls when it exceeds the window height.
- The address dialog no longer truncates the "Street and house number" label.

### Known limitations
- Tested exclusively with the **Phomemo M220** (USB, 203 DPI). Other Phomemo models and
  other thermal label printers are not guaranteed to work.
