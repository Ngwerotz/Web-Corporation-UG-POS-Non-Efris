# Web Corporation UG POS Non Efris

Android till for a POS machine. It lives beside the desktop app in `opentill` and does not replace it.

Sign in with `cashier` / `1234` or `manager` / `2468`. Sales and stock stay on the device. A completed sale prints two slips: **CUSTOMER COPY**, then **TILL COPY**. The slip says it is a till receipt and is not an EFRIS document.

## Printer

Open the printer icon and choose one connection:

- **Built-in** for a Sunmi POS with the printer in the machine.
- **Bluetooth** after the printer is paired in Android settings.
- **Network** for a printer on the shop network. Most listen on port `9100`.

Use 58mm only when the roll is the narrow one. Counter printers are usually 80mm.

## Install

```bash
flutter build apk --release
```

The file is `build/app/outputs/flutter-apk/app-release.apk`. Copy it onto the POS machine and install it, or run `flutter install` with the machine connected.
