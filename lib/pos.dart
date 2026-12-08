import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api.dart';
import 'checkout.dart';
import 'data_view.dart';

class Product {
  const Product(this.id, this.name, this.price, this.stock, this.sku);
  final String id, name, sku;
  final int price;
  final int? stock;
  static Product? parse(Json row) {
    final id = row['id'],
        name = row['name'],
        price = row['selling_price'],
        stock = row['available_stock'];
    if (id is! String ||
        name is! String ||
        price is! int ||
        price < 0 ||
        row['is_active'] == false) {
      return null;
    }
    return Product(
      id,
      name,
      price,
      row['track_stock'] == true && stock is int ? stock : null,
      '${row['sku'] ?? ''}',
    );
  }
}

class Cart extends ChangeNotifier {
  final _lines = <String, (Product, int)>{};
  Iterable<(Product, int)> get lines => List.unmodifiable(_lines.values);
  int quantity(String id) => _lines[id]?.$2 ?? 0;
  int get count => _lines.values.fold(0, (n, l) => n + l.$2);
  int get subtotal => _lines.values.fold(0, (n, l) => n + l.$1.price * l.$2);
  void change(Product p, int delta) {
    final qty = quantity(p.id) + delta;
    if (qty < 0 || (delta > 0 && p.stock != null && qty > p.stock!)) return;
    if (qty == 0) {
      _lines.remove(p.id);
    } else {
      _lines[p.id] = (p, qty);
    }
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}

class Catalog extends StatefulWidget {
  const Catalog(this.api, this.profile, {super.key});
  final Json profile;
  final BusinessApi api;
  @override
  State<Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<Catalog> {
  String search = '';
  Future<List<Product>> load() async {
    final result = <Product>[];
    for (int page = 1; ; page++) {
      final rows = await widget.api.request(
        'GET',
        'products',
        query: {'status': 'active', 'page': '$page', 'limit': '100'},
      );
      if (rows is! List) throw const FormatException();
      result.addAll(
        rows.whereType<Json>().map(Product.parse).whereType<Product>(),
      );
      if (rows.length < 100) return result;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(labelText: 'Cari nama atau SKU'),
            onChanged: (s) => setState(() => search = s.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: DataView(
            api: widget.api,
            load: load,
            builder: (data, refresh) {
              final rows = (data as List<Product>)
                  .where(
                    (p) => '${p.name} ${p.sku}'.toLowerCase().contains(search),
                  )
                  .toList();
              if (rows.isEmpty) {
                return Center(
                  child: Text(
                    search.isEmpty
                        ? 'Belum ada produk aktif.'
                        : 'Tidak ada hasil.',
                  ),
                );
              }
              return ListView.builder(
                itemCount: rows.length,
                itemBuilder: (_, i) => ProductTile(rows[i]),
              );
            },
          ),
        ),
        if (widget.profile['id'] is String)
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Checkout(widget.api, cart, widget.profile),
              ),
            ),
            child: const Text('Periksa pembayaran tertunda'),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed: cart.count == 0
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider.value(
                        value: cart,
                        child: CartPage(
                          api: widget.api,
                          profile: widget.profile,
                        ),
                      ),
                    ),
                  ),
            child: Text(
              'Keranjang · ${cart.count} botol · ${rupiah(cart.subtotal)}',
            ),
          ),
        ),
      ],
    );
  }
}

class ProductTile extends StatelessWidget {
  const ProductTile(this.product, {super.key});
  final Product product;
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>(), p = product;
    final qty = cart.quantity(p.id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.name),
              Text(rupiah(p.price)),
              if (p.stock != null) Text('Stok: ${p.stock}'),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Kurangi ${p.name}',
                onPressed: qty > 0 ? () => cart.change(p, -1) : null,
                icon: const Icon(Icons.remove),
              ),
              Text('$qty'),
              IconButton(
                tooltip: 'Tambah ${p.name}',
                onPressed: p.stock == null || qty < p.stock!
                    ? () => cart.change(p, 1)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key, required this.api, required this.profile});
  final Json profile;
  final BusinessApi api;
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: SafeArea(
        child: ListView(
          children: [
            for (final line in cart.lines) ProductTile(line.$1),
            ListTile(
              title: const Text('Subtotal sementara'),
              trailing: Text(rupiah(cart.subtotal)),
            ),
            FilledButton(
              onPressed: cart.count == 0 || profile['id'] is! String
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Checkout(api, cart, profile),
                      ),
                    ),
              child: const Text('Pembayaran'),
            ),
          ],
        ),
      ),
    );
  }
}
