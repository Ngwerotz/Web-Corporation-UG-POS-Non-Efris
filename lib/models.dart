enum PayMethod { cash, mtn, airtel, card }

enum PrinterLink { builtin, bluetooth, network }

class Product {
  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.stock,
    this.service = false,
  });

  final String id;
  final String name;
  final int price;
  final String unit;
  int stock;
  final bool service;
}

class CartLine {
  CartLine({required this.product, this.qty = 1});

  final Product product;
  int qty;

  int get total => product.price * qty;
}

class SaleLine {
  SaleLine({required this.name, required this.qty, required this.unit, required this.price, required this.total});

  final String name;
  final int qty;
  final String unit;
  final int price;
  final int total;

  Map<String, Object> toJson() => {
        "name": name,
        "qty": qty,
        "unit": unit,
        "price": price,
        "total": total,
      };

  factory SaleLine.fromJson(Map<String, dynamic> json) => SaleLine(
        name: json["name"] as String,
        qty: json["qty"] as int,
        unit: json["unit"] as String,
        price: json["price"] as int,
        total: json["total"] as int,
      );
}

class Sale {
  Sale({
    required this.number,
    required this.createdAt,
    required this.lines,
    required this.total,
    required this.method,
    required this.cashier,
    required this.branch,
    required this.till,
    this.tendered = 0,
  });

  final String number;
  final DateTime createdAt;
  final List<SaleLine> lines;
  final int total;
  final PayMethod method;
  final String cashier;
  final String branch;
  final String till;
  final int tendered;

  int get change => method == PayMethod.cash ? (tendered - total).clamp(0, 1 << 31) : 0;

  Map<String, Object> toJson() => {
        "number": number,
        "createdAt": createdAt.toIso8601String(),
        "lines": lines.map((line) => line.toJson()).toList(),
        "total": total,
        "method": method.name,
        "cashier": cashier,
        "branch": branch,
        "till": till,
        "tendered": tendered,
      };

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
        number: json["number"] as String,
        createdAt: DateTime.parse(json["createdAt"] as String),
        lines: (json["lines"] as List).map((item) => SaleLine.fromJson(item as Map<String, dynamic>)).toList(),
        total: json["total"] as int,
        method: PayMethod.values.byName(json["method"] as String),
        cashier: json["cashier"] as String,
        branch: json["branch"] as String,
        till: json["till"] as String,
        tendered: json["tendered"] as int? ?? 0,
      );
}

String ugx(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index += 1) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(",");
    buffer.write(digits[index]);
  }
  return "${negative ? "-" : ""}UGX $buffer";
}

String payLabel(PayMethod method) {
  switch (method) {
    case PayMethod.cash:
      return "Cash";
    case PayMethod.mtn:
      return "MTN MoMo";
    case PayMethod.airtel:
      return "Airtel Money";
    case PayMethod.card:
      return "Card";
  }
}
