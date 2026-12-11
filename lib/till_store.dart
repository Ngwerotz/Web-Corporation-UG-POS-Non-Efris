import "dart:convert";

import "package:flutter/foundation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "models.dart";
import "printer_service.dart";

class Staff {
  const Staff({required this.name, required this.username, required this.password});

  final String name;
  final String username;
  final String password;
}

class TillStore extends ChangeNotifier {
  TillStore(this._prefs);

  final SharedPreferences _prefs;
  final printer = PosPrinter();

  static const _staff = [
    Staff(name: "Amina Kato", username: "cashier", password: "1234"),
    Staff(name: "Samuel Okello", username: "manager", password: "2468"),
  ];

  Staff? user;
  late List<Product> products;
  final cart = <CartLine>[];
  PayMethod method = PayMethod.cash;
  int tendered = 0;
  late PrinterSettings printerSettings;
  late List<Sale> sales;
  int _next = 1;
  String? lastError;

  static Future<TillStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    final store = TillStore(prefs);
    store._load();
    return store;
  }

  void _load() {
    products = _seed();
    final savedStock = _prefs.getString("stock");
    if (savedStock != null) {
      final map = jsonDecode(savedStock) as Map<String, dynamic>;
      for (final product in products) {
        final qty = map[product.id];
        if (qty is int) product.stock = qty;
      }
    }
    printerSettings = PrinterSettings.fromJson(
      jsonDecode(_prefs.getString("printer") ?? "{}") as Map<String, dynamic>,
    );
    sales = [
      for (final item in jsonDecode(_prefs.getString("sales") ?? "[]") as List)
        Sale.fromJson(item as Map<String, dynamic>),
    ];
    _next = _prefs.getInt("next") ?? 1;
  }

  List<Product> _seed() => [
        Product(id: "milk", name: "Fresh milk 1L", price: 2800, unit: "L", stock: 40),
        Product(id: "bread", name: "White bread", price: 4500, unit: "loaf", stock: 24),
        Product(id: "rice", name: "Rice 1kg", price: 4500, unit: "kg", stock: 30),
        Product(id: "sugar", name: "Sugar 1kg", price: 5200, unit: "kg", stock: 18),
        Product(id: "soap", name: "Bar soap", price: 1500, unit: "bar", stock: 50),
        Product(id: "water", name: "Drinking water 500ml", price: 1000, unit: "bottle", stock: 80),
        Product(id: "eggs", name: "Eggs tray", price: 12000, unit: "tray", stock: 12),
        Product(id: "oil", name: "Cooking oil 1L", price: 8500, unit: "L", stock: 16),
        Product(id: "airtime", name: "Airtime", price: 1000, unit: "unit", stock: 0, service: true),
      ];

  bool signIn(String username, String password) {
    for (final person in _staff) {
      if (person.username == username.trim() && person.password == password) {
        user = person;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void signOut() {
    user = null;
    cart.clear();
    notifyListeners();
  }

  int get total => cart.fold(0, (sum, line) => sum + line.total);

  void add(Product product) {
    final existing = cart.where((line) => line.product.id == product.id);
    if (existing.isNotEmpty) {
      if (!product.service && existing.first.qty >= product.stock) return;
      existing.first.qty += 1;
    } else {
      if (!product.service && product.stock < 1) return;
      cart.add(CartLine(product: product));
    }
    notifyListeners();
  }

  void changeQty(CartLine line, int delta) {
    final next = line.qty + delta;
    if (next < 1) {
      cart.remove(line);
    } else if (line.product.service || next <= line.product.stock) {
      line.qty = next;
    }
    notifyListeners();
  }

  void setMethod(PayMethod next) {
    method = next;
    if (next != PayMethod.cash) tendered = 0;
    notifyListeners();
  }

  void setTendered(int value) {
    tendered = value;
    notifyListeners();
  }

  Future<Sale?> charge() async {
    if (cart.isEmpty || user == null) return null;
    if (method == PayMethod.cash && tendered < total) {
      lastError = "Enter the cash received. It has to cover the total.";
      notifyListeners();
      return null;
    }
    lastError = null;
    final sale = Sale(
      number: "POS-${_next.toString().padLeft(6, "0")}",
      createdAt: DateTime.now(),
      lines: [
        for (final line in cart)
          SaleLine(name: line.product.name, qty: line.qty, unit: line.product.unit, price: line.product.price, total: line.total),
      ],
      total: total,
      method: method,
      cashier: user!.name,
      branch: printerSettings.branch,
      till: printerSettings.till,
      tendered: method == PayMethod.cash ? tendered : total,
    );
    for (final line in cart) {
      if (!line.product.service) line.product.stock -= line.qty;
    }
    _next += 1;
    sales.insert(0, sale);
    cart.clear();
    tendered = 0;
    await _persist();
    notifyListeners();
    try {
      await printer.printBothCopies(sale, printerSettings);
    } catch (error) {
      lastError = "Sale ${sale.number} is saved. Printing failed: $error";
    }
    notifyListeners();
    return sale;
  }

  Future<void> reprint(Sale sale) async {
    lastError = null;
    try {
      await printer.printBothCopies(sale, printerSettings);
    } catch (error) {
      lastError = "Printing failed: $error";
    }
    notifyListeners();
  }

  Future<void> savePrinter(PrinterSettings next) async {
    printerSettings = next;
    await _prefs.setString("printer", jsonEncode(next.toJson()));
    notifyListeners();
  }

  Future<void> _persist() async {
    await _prefs.setString(
      "stock",
      jsonEncode({for (final product in products) product.id: product.stock}),
    );
    await _prefs.setString("sales", jsonEncode(sales.take(200).map((sale) => sale.toJson()).toList()));
    await _prefs.setInt("next", _next);
  }
}
