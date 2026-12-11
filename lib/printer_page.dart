import "package:flutter/material.dart";
import "package:print_bluetooth_thermal/print_bluetooth_thermal.dart";

import "models.dart";
import "printer_service.dart";
import "till_store.dart";

class PrinterPage extends StatefulWidget {
  const PrinterPage({super.key, required this.store});

  final TillStore store;

  @override
  State<PrinterPage> createState() => _PrinterPageState();
}

class _PrinterPageState extends State<PrinterPage> {
  late PrinterLink _link;
  late final TextEditingController _host;
  late final TextEditingController _port;
  late final TextEditingController _branch;
  late final TextEditingController _till;
  late bool _narrow;
  String _mac = "";
  String _name = "";
  List<BluetoothInfo> _paired = [];
  String? _note;

  @override
  void initState() {
    super.initState();
    final current = widget.store.printerSettings;
    _link = current.link;
    _host = TextEditingController(text: current.host);
    _port = TextEditingController(text: "${current.port}");
    _branch = TextEditingController(text: current.branch);
    _till = TextEditingController(text: current.till);
    _narrow = current.narrow;
    _mac = current.bluetoothMac;
    _name = current.bluetoothName;
  }

  @override
  void dispose() {
    _host.dispose();
    _port.dispose();
    _branch.dispose();
    _till.dispose();
    super.dispose();
  }

  Future<void> _loadPaired() async {
    final allowed = await PrintBluetoothThermal.isPermissionBluetoothGranted;
    if (!allowed) {
      setState(() => _note = "Allow Bluetooth, then look again.");
      return;
    }
    final items = await PrintBluetoothThermal.pairedBluetooths;
    setState(() {
      _paired = items;
      _note = items.isEmpty ? "No paired printers. Pair the printer in Android settings first." : null;
    });
  }

  Future<void> _save() async {
    final port = int.tryParse(_port.text.trim()) ?? 9100;
    await widget.store.savePrinter(PrinterSettings(
      link: _link,
      host: _host.text.trim(),
      port: port,
      bluetoothMac: _mac,
      bluetoothName: _name,
      narrow: _narrow,
      branch: _branch.text.trim().isEmpty ? "Kampala Counter" : _branch.text.trim(),
      till: _till.text.trim().isEmpty ? "Till 1" : _till.text.trim(),
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Printer")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text("Each sale prints two slips: the customer copy, then the till copy.", style: TextStyle(height: 1.4)),
          const SizedBox(height: 16),
          SegmentedButton<PrinterLink>(
            segments: const [
              ButtonSegment(value: PrinterLink.builtin, label: Text("Built-in")),
              ButtonSegment(value: PrinterLink.bluetooth, label: Text("Bluetooth")),
              ButtonSegment(value: PrinterLink.network, label: Text("Network")),
            ],
            selected: {_link},
            onSelectionChanged: (value) => setState(() => _link = value.first),
          ),
          const SizedBox(height: 16),
          if (_link == PrinterLink.builtin)
            const Text("Use this on a Sunmi POS. The built-in printer receives both copies."),
          if (_link == PrinterLink.network) ...[
            TextField(controller: _host, decoration: const InputDecoration(labelText: "Printer address", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _port, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Port", border: OutlineInputBorder())),
            const SizedBox(height: 8),
            const Text("Most counter printers listen on port 9100."),
          ],
          if (_link == PrinterLink.bluetooth) ...[
            FilledButton.tonal(onPressed: _loadPaired, child: const Text("Look for paired printers")),
            if (_note != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_note!)),
            for (final item in _paired)
              RadioListTile<String>(
                value: item.macAdress,
                groupValue: _mac,
                title: Text(item.name),
                subtitle: Text(item.macAdress),
                onChanged: (value) => setState(() {
                  _mac = value ?? "";
                  _name = item.name;
                }),
              ),
            if (_mac.isNotEmpty && _paired.isEmpty) Text("Saved printer: $_name $_mac"),
          ],
          const SizedBox(height: 18),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _narrow,
            title: const Text("58mm paper"),
            subtitle: const Text("Leave this off for an 80mm till printer."),
            onChanged: (value) => setState(() => _narrow = value),
          ),
          TextField(controller: _branch, decoration: const InputDecoration(labelText: "Branch printed on the slip", border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _till, decoration: const InputDecoration(labelText: "Till printed on the slip", border: OutlineInputBorder())),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD80100), minimumSize: const Size.fromHeight(52)),
            child: const Text("Save printer"),
          ),
        ],
      ),
    );
  }
}
