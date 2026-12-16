# AddressPrinter

<img src="Resources/preview_256.png" alt="AddressPrinter icon" width="64" align="left" hspace="12">

Automatically prints address, sender, and #PORTO labels on a thermal label printer.

**AddressPrinter was built for Phomemo label printers and was exclusively tested with the Phomemo M220 (USB, 203 DPI).** Other printers or models are not guaranteed to be supported.

<br clear="left">

![The AddressPrinter main window: a printer selector and the buttons Print #PORTO, Print sender, Print address, Print from address book and Settings](docs/screenshot-main.png)

## Download

Grab the latest build from the [Releases](https://github.com/slohmaier/AddressPrinter/releases) page:

- **Installer** (`AddressPrinter-Setup-<version>.exe`) – Start Menu entry, optional
  desktop icon and a clean uninstall via Programs & Features.
- **Portable** (`AddressPrinter.exe`) – a single self-contained file, no .NET runtime
  to install. Just run it; settings live in `%APPDATA%\AddressPrinter`.

Both files are Authenticode-signed with a personal development certificate, so Windows
SmartScreen may still warn on machines that do not trust it – choose
"More info → Run anyway".

## Features

- **Print #PORTO** – prints the large `#PORTO` headline with a DHL code underneath. For more about the Deutsche Post mobile stamp, see [Mobile Briefmarke](https://www.deutschepost.de/de/m/mobile-briefmarke.html).
- **Print sender** – prints the sender address configured in settings.
- **Print address** – input dialog for name, street, post code/city, and optional country; prints the recipient label. Optionally save to the address book via "Print & Save".
- **Address book** – store, select, edit, print or delete recurring recipients; edit via the Edit button, double-click or F2.
- **Label size** – width and height of the loaded label (in mm) configured in settings; the layout adapts automatically.
- **First-run welcome** – on first start a welcome screen asks for the printer and label width/height; it can be skipped and changed later in the settings.
- **Theme** – light, dark, or follow system.
- **Localisation** – 8 languages: English, German, Spanish, French, Italian, Japanese, Dutch, Portuguese.

## Usage

| Action | Effect |
| --- | --- |
| Print #PORTO | Prompts for the DHL code, then prints the `#PORTO` label |
| Print sender | Prints the sender address configured in the settings |
| Print address | Prompts for a recipient, then prints the address label |
| Print from address book | Opens the address book to edit, print or delete a saved recipient |
| Settings… | Printer, theme, language, sender and label size |

![The Print #PORTO dialog with a DHL code entered](docs/screenshot-porto.png)

![The Enter address dialog with name, street, postal code/city and country](docs/screenshot-address.png)

![The Address book dialog listing saved recipients with Print, Delete and Close](docs/screenshot-addressbook.png)

![The Settings dialog with printer, appearance, sender and label size](docs/screenshot-settings.png)

![Printed labels on a white envelope: sender address top left, #PORTO 123456 top right and recipient address bottom right](docs/demo-labels.jpg)

### Accessibility

The interface is fully keyboard-operable and screen-reader friendly: every control is
reachable with Tab, carries an accessible name, and the light/dark themes keep sufficient
contrast. Print result and errors are surfaced as standard dialogs.

## Requirements

- Windows 10 (Build 1903+) or Windows 11 (for the dark title bar)
- [.NET 10 SDK](https://dotnet.microsoft.com/) (build only)
- An installed Phomemo M220 printer driver (visible as a Windows printer)
- USB connection to the printer

## Build and Run

```powershell
dotnet build -c Debug
dotnet run
```

The executable will be at `bin\Debug\net10.0-windows\AddressPrinter.exe`.

## Configuration

Settings are stored as JSON in `%APPDATA%\AddressPrinter\`:

- `settings.json` – printer, sender, label size, theme, language
- `addressbook.json` – saved recipients

Command-line flags for testing:

- `--reset-welcome` – re-opens the first-run welcome screen on the next start; other settings are kept.
- `--reset-settings` – deletes `settings.json` so the app starts like a fresh install (`addressbook.json` is kept).

## Important Note

This software has been tested exclusively with a **Phomemo M220** (via USB). Functionality with other Phomemo models or other thermal label printers is not guaranteed.

## License

MIT – see [LICENSE](LICENSE).