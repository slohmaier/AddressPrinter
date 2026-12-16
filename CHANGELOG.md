# Changelog

Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.1.0] - 2026-12-15

### Added
- Address book editing: an "Edit" button, double-click and F2 open the selected address
  in the address dialog; saving updates the entry in place.
- First-run welcome screen asking for printer and label width/height, shown once until
  completed or skipped; existing installations see it once as well.
- Demo photo of printed labels on an envelope in the README.
- Command-line flags `--reset-welcome` (re-open the welcome screen) and `--reset-settings`
  (delete `settings.json`) for testing.

### Changed
- All text entry fields (#PORTO code, addresses, sender, label size and printer) are explicit
  single-line inputs; pasted line breaks are stripped or collapsed.

### Fixed
- Custom label sizes from the settings are now validated against the printer driver's
  print ticket before printing. Without this the driver could fall back to its default
  paper size, clipping the label and feeding an extra blank label.

## [1.0.2] - 2026-12-06

### Fixed
- Labels outside a group box ("Printer:", "Name", "Street and house number", the #PORTO hint)
  inherited the system's black foreground and were unreadable on the dark theme. Every window now
  applies the themed window style explicitly, because an implicit style for `Window` does not
  reach `Window` subclasses.
- Screenshots regenerated with the corrected text colours.

## [1.0.1] - 2026-12-06

### Changed
- Controls follow the theme in both modes. Combo boxes, buttons, text fields, group boxes,
  list rows and scroll bars now draw from the app palette instead of the Aero defaults, so
  nothing turns light on hover or when a list is scrolled in dark mode.
- Keyboard focus is marked with an accent ring, and disabled controls are visibly dimmed.
- Light theme borders are darker, so control boundaries stay visible against the window.

### Fixed
- The printer label and the printer list no longer overlap on the main window; the list uses
  the remaining width and the label keeps its space at every window size.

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
