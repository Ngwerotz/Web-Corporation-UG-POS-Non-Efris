import "package:flutter/material.dart";
import "package:flutter/services.dart";

import "models.dart";
import "printer_page.dart";
import "till_store.dart";

class SellPage extends StatelessWidget {
  const SellPage({super.key, required this.store});

  final TillStore store;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(store.printerSettings.till, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            Text(store.printerSettings.branch, style: const TextStyle(fontSize: 12, color: Color(0xFF6B625E))),
          ],
        ),
        actions: [
          IconButton(
            tooltip: "Printer",
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PrinterPage(store: store))),
            icon: const Icon(Icons.print_outlined),
          ),
          IconButton(tooltip: "Sign out", onPressed: store.signOut, icon: const Icon(Icons.logout)),
        ],
      ),
      body: wide
          ? Row(children: [Expanded(flex: 3, child: _Catalog(store: store)), SizedBox(width: 380, child: _Ticket(store: store))])
          : Column(children: [Expanded(child: _Catalog(store: store)), SizedBox(height: 280, child: _Ticket(store: store))]),
    );
  }
}

class _Catalog extends StatelessWidget {
  const _Catalog({required this.store});

  final TillStore store;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, mainAxisExtent: 112, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: store.products.length,
      itemBuilder: (context, index) {
        final product = store.products[index];
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => store.add(product),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, maxLines: 2, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF201A1A))),
                  const Spacer(),
                  Text(ugx(product.price), style: const TextStyle(color: Color(0xFFD80100), fontWeight: FontWeight.w800)),
                  Text(product.service ? "Service" : "${product.stock} ${product.unit} left", style: const TextStyle(fontSize: 12, color: Color(0xFF6B625E))),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Ticket extends StatefulWidget {
  const _Ticket({required this.store});

  final TillStore store;

  @override
  State<_Ticket> createState() => _TicketState();
}

class _TicketState extends State<_Ticket> {
  final _cash = TextEditingController();

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  Future<void> _charge() async {
    final sale = await widget.store.charge();
    if (!mounted || sale == null) return;
    final error = widget.store.lastError;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error ?? "${sale.number} printed. Customer copy and till copy."),
      action: SnackBarAction(label: "Print again", onPressed: () => widget.store.reprint(sale)),
    ));
    _cash.clear();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return Material(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(child: Text("Ticket", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF4F95D0)))),
                Text(store.user?.name ?? "", style: const TextStyle(color: Color(0xFF6B625E))),
              ],
            ),
            Expanded(
              child: store.cart.isEmpty
                  ? const Center(child: Text("Tap a product to start the sale."))
                  : ListView(
                      children: [
                        for (final line in store.cart)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(line.product.name),
                            subtitle: Text(ugx(line.total)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(onPressed: () => store.changeQty(line, -1), icon: const Icon(Icons.remove_circle_outline)),
                                Text("${line.qty}"),
                                IconButton(onPressed: () => store.changeQty(line, 1), icon: const Icon(Icons.add_circle_outline)),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
            Text(ugx(store.total), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFFD80100))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final method in PayMethod.values)
                  ChoiceChip(
                    label: Text(payLabel(method)),
                    selected: store.method == method,
                    onSelected: (_) => store.setMethod(method),
                  ),
              ],
            ),
            if (store.method == PayMethod.cash) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _cash,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: "Cash received", border: OutlineInputBorder(), isDense: true),
                onChanged: (value) => store.setTendered(int.tryParse(value) ?? 0),
              ),
            ],
            if (store.lastError != null)
              Padding(padding: const EdgeInsets.only(top: 8), child: Text(store.lastError!, style: const TextStyle(color: Color(0xFFD80100)))),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: store.cart.isEmpty ? null : _charge,
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD80100), minimumSize: const Size.fromHeight(52)),
              child: const Text("Charge and print 2 copies"),
            ),
          ],
        ),
      ),
    );
  }
}
