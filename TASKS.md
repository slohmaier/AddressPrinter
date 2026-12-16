# TASKS – AddressPrinter

## Open
- Verify the print layout on real Phomemo M220 hardware for all label sizes.
- Test the portable single-file exe and the installer on a clean Windows 10/11 system.
- Re-check all 8 language files whenever a new UI string is added (IRON RULE 2).
- Test the welcome screen and address book editing on a fresh install (no `settings.json`).

## Done
- v1.0.0: initial release – #PORTO, sender and address printing, address book,
  configurable label size, themes, 8 languages.
- Inno Setup installer with Certum code signing (installer + uninstaller + portable exe).
- CHANGELOG.md, README download/usage/accessibility sections.
- v1.0.1: themed controls (`Themes/Controls.xaml`), accent focus ring, printer row layout fix,
  new postcard app icon, portable build as a single file.
- v1.0.2: themed window style applied to every window, label contrast fix on dark theme,
  screenshots regenerated.
- v1.1.0: validated custom-size print ticket fix (M220 40 x 30 mm labels print on one label),
  address book editing (button, double-click, F2), first-run welcome screen, demo photo in
  README, all 8 language files updated.
