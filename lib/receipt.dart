import "package:esc_pos_utils_plus/esc_pos_utils_plus.dart";

import "models.dart";

Future<List<int>> receiptBytes({
  required Sale sale,
  required String copyLabel,
  required bool narrow,
}) async {
  final profile = await CapabilityProfile.load();
  final generator = Generator(narrow ? PaperSize.mm58 : PaperSize.mm80, profile);
  final center = const PosStyles(align: PosAlign.center, bold: true);
  final right = const PosStyles(align: PosAlign.right);
  final bytes = <int>[];
  bytes.addAll(generator.text("Web Corporation", styles: center.copyWith(height: PosTextSize.size2, width: PosTextSize.size2)));
  bytes.addAll(generator.text(copyLabel, styles: center));
  bytes.addAll(generator.hr());
  bytes.addAll(generator.text(sale.branch, styles: const PosStyles(bold: true, align: PosAlign.center)));
  bytes.addAll(generator.text(sale.till, styles: const PosStyles(align: PosAlign.center)));
  bytes.addAll(generator.text(sale.number, styles: center));
  bytes.addAll(generator.hr());
  bytes.addAll(generator.row([
    PosColumn(text: "Date", width: 4),
    PosColumn(text: _stamp(sale.createdAt), width: 8, styles: right),
  ]));
  bytes.addAll(generator.hr());
  for (final line in sale.lines) {
    bytes.addAll(generator.row([
      PosColumn(text: line.name, width: 8, styles: const PosStyles(bold: true)),
      PosColumn(text: ugx(line.total), width: 4, styles: right),
    ]));
    bytes.addAll(generator.text("${line.qty} ${line.unit} x ${ugx(line.price)}"));
  }
  bytes.addAll(generator.hr());
  bytes.addAll(generator.row([
    PosColumn(text: "TOTAL", width: 6, styles: const PosStyles(bold: true, height: PosTextSize.size2)),
    PosColumn(text: ugx(sale.total), width: 6, styles: right.copyWith(bold: true, height: PosTextSize.size2)),
  ]));
  bytes.addAll(generator.row([
    PosColumn(text: "Payment", width: 6),
    PosColumn(text: payLabel(sale.method), width: 6, styles: right),
  ]));
  if (sale.method == PayMethod.cash) {
    bytes.addAll(generator.row([
      PosColumn(text: "Tendered", width: 6),
      PosColumn(text: ugx(sale.tendered), width: 6, styles: right),
    ]));
    bytes.addAll(generator.row([
      PosColumn(text: "Change", width: 6),
      PosColumn(text: ugx(sale.change), width: 6, styles: right),
    ]));
  }
  bytes.addAll(generator.hr());
  bytes.addAll(generator.text("Served by ${sale.cashier}", styles: const PosStyles(align: PosAlign.center)));
  bytes.addAll(generator.text("Thank you", styles: center));
  bytes.addAll(generator.feed(1));
  bytes.addAll(generator.text("Till receipt. This is not an EFRIS document.", styles: const PosStyles(align: PosAlign.center)));
  bytes.addAll(generator.feed(3));
  bytes.addAll(generator.cut());
  return bytes;
}

String _stamp(DateTime value) {
  final local = value.toLocal();
  String two(int number) => number.toString().padLeft(2, "0");
  return "${local.year}-${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}";
}
