import "dart:io";

import "package:print_bluetooth_thermal/print_bluetooth_thermal.dart";
import "package:sunmi_printer_plus/sunmi_printer_plus.dart";

import "models.dart";
import "receipt.dart";

class PrinterSettings {
  PrinterSettings({
    this.link = PrinterLink.builtin,
    this.host = "",
    this.port = 9100,
    this.bluetoothMac = "",
    this.bluetoothName = "",
    this.narrow = false,
    this.branch = "Kampala Counter",
    this.till = "Till 1",
  });

  PrinterLink link;
  String host;
  int port;
  String bluetoothMac;
  String bluetoothName;
  bool narrow;
  String branch;
  String till;

  Map<String, Object> toJson() => {
        "link": link.name,
        "host": host,
        "port": port,
        "bluetoothMac": bluetoothMac,
        "bluetoothName": bluetoothName,
        "narrow": narrow,
        "branch": branch,
        "till": till,
      };

  factory PrinterSettings.fromJson(Map<String, dynamic> json) => PrinterSettings(
        link: PrinterLink.values.byName(json["link"] as String? ?? "builtin"),
        host: json["host"] as String? ?? "",
        port: json["port"] as int? ?? 9100,
        bluetoothMac: json["bluetoothMac"] as String? ?? "",
        bluetoothName: json["bluetoothName"] as String? ?? "",
        narrow: json["narrow"] as bool? ?? false,
        branch: json["branch"] as String? ?? "Kampala Counter",
        till: json["till"] as String? ?? "Till 1",
      );
}

class PosPrinter {
  Future<void> printBothCopies(Sale sale, PrinterSettings settings) async {
    final customer = await receiptBytes(sale: sale, copyLabel: "CUSTOMER COPY", narrow: settings.narrow);
    final till = await receiptBytes(sale: sale, copyLabel: "TILL COPY", narrow: settings.narrow);
    await _send(customer, settings);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await _send(till, settings);
  }

  Future<void> _send(List<int> bytes, PrinterSettings settings) async {
    switch (settings.link) {
      case PrinterLink.builtin:
        final result = await SunmiPrinter.printEscPos(bytes);
        if (result != null && result.toLowerCase().contains("fail")) {
          throw Exception("The built-in printer did not accept the receipt.");
        }
      case PrinterLink.bluetooth:
        if (settings.bluetoothMac.isEmpty) throw Exception("Choose a paired Bluetooth printer.");
        final allowed = await PrintBluetoothThermal.isPermissionBluetoothGranted;
        if (!allowed) throw Exception("Allow Bluetooth so this till can reach the printer.");
        final connected = await PrintBluetoothThermal.connect(macPrinterAddress: settings.bluetoothMac);
        if (!connected) throw Exception("Could not connect to ${settings.bluetoothName}.");
        final wrote = await PrintBluetoothThermal.writeBytes(bytes);
        if (!wrote) throw Exception("The Bluetooth printer did not accept the receipt.");
      case PrinterLink.network:
        final host = settings.host.trim();
        if (host.isEmpty) throw Exception("Enter the printer address.");
        final socket = await Socket.connect(host, settings.port, timeout: const Duration(seconds: 5));
        try {
          socket.add(bytes);
          await socket.flush();
        } finally {
          await socket.close();
        }
    }
  }
}
