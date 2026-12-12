import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api.dart';
import 'checkout.dart';
import 'data_view.dart';
import 'ui/tea_design.dart';

class Product {
  const Product(
    this.id,
    this.name,
    this.price,
    this.stock,
    this.sku, {
    this.category = '',
  });
  final String id, name, sku;
  final int price;
  final int? stock;
  final String category;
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
      category: '${row['category'] ?? ''}',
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
  String category = 'Semua';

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
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: TeaSearchField(
            hint: 'Cari produk...',
            onChanged: (s) => setState(() => search = s.trim().toLowerCase()),
          ),
        ),
        Expanded(
          child: DataView(
            api: widget.api,
            load: load,
            builder: (data, refresh) {
              final all = (data as List<Product>);
              final categories = <String>{
                'Semua',
                for (final p in all)
                  if (p.category.trim().isNotEmpty) p.category.trim(),
              };
              final active = categories.contains(category) ? category : 'Semua';
              final rows = all
                  .where(
                    (p) => '${p.name} ${p.sku}'.toLowerCase().contains(search),
                  )
                  .where((p) => active == 'Semua' || p.category == active)
                  .toList();
              return Column(
                children: [
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      children: [
                        for (final item in categories)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(item),
                              selected: active == item,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => category = item),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (widget.profile['id'] is String)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  Checkout(widget.api, cart, widget.profile),
                            ),
                          ),
                          child: const Text(
                            'Periksa pembayaran tertunda',
                            textAlign: TextAlign.end,
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: rows.isEmpty
                        ? TeaRefreshEmpty(
                            onRefresh: () async => refresh(),
                            icon: Icons.local_drink_outlined,
                            title: search.isEmpty && active == 'Semua'
                                ? 'Belum ada produk aktif'
                                : 'Tidak ada produk yang cocok',
                            message: search.isEmpty && active == 'Semua'
                                ? 'Produk aktif dari katalog akan tersedia untuk transaksi.'
                                : 'Periksa kata kunci dan kategori yang dipilih.',
                          )
                        : RefreshIndicator(
                            color: Tea.brown,
                            onRefresh: () async => refresh(),
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                              itemCount: rows.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, i) => ProductTile(rows[i]),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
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
            child: Row(
              children: [
                const Icon(Icons.shopping_bag_outlined, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Keranjang · ${cart.count} botol · ${rupiah(cart.subtotal)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 18),
              ],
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
    final canAdd = p.stock == null || qty < p.stock!;
    return TeaCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        children: [
          const ProductThumb(size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Tea.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  rupiah(p.price),
                  style: const TextStyle(fontSize: 12.5, color: Tea.brownSoft),
                ),
                if (p.stock != null && p.stock! <= 5)
                  Text(
                    'Sisa ${p.stock} botol',
                    style: const TextStyle(fontSize: 10.5, color: Tea.amber),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (qty == 0)
            IconButton(
              tooltip: 'Tambah ${p.name}',
              onPressed: canAdd ? () => cart.change(p, 1) : null,
              style: IconButton.styleFrom(
                backgroundColor: Tea.yellow,
                foregroundColor: Tea.ink,
                disabledBackgroundColor: Tea.sand,
                minimumSize: const Size(34, 34),
                maximumSize: const Size(34, 34),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.add, size: 19),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepButton(
                  tooltip: 'Kurangi ${p.name}',
                  icon: Icons.remove,
                  onPressed: () => cart.change(p, -1),
                ),
                SizedBox(
                  width: 26,
                  child: Text(
                    '$qty',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _StepButton(
                  tooltip: 'Tambah ${p.name}',
                  icon: Icons.add,
                  filled: true,
                  onPressed: canAdd ? () => cart.change(p, 1) : null,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    constraints: const BoxConstraints.tightFor(width: 30, height: 30),
    padding: EdgeInsets.zero,
    visualDensity: VisualDensity.compact,
    style: IconButton.styleFrom(
      backgroundColor: filled ? Tea.yellow : Tea.sand,
      foregroundColor: Tea.ink,
      disabledBackgroundColor: Tea.line,
      minimumSize: const Size(30, 30),
      maximumSize: const Size(30, 30),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    icon: Icon(icon, size: 17),
  );
}

class CartPage extends StatefulWidget {
  const CartPage({super.key, required this.api, required this.profile});
  final Json profile;
  final BusinessApi api;
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool ktm = false;
  Json get policy =>
      widget.profile['checkout'] is Json ? widget.profile['checkout'] : {};
  int get rate =>
      policy['ktm_enabled'] != false &&
          policy['ktm_discount_per_unit'] is int &&
          policy['ktm_discount_per_unit'] >= 0
      ? policy['ktm_discount_per_unit']
      : 0;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final total = previewTotal(cart, ktm ? rate : 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: SafeArea(
        top: false,
        child: cart.count == 0
            ? const TeaEmpty(
                icon: Icons.shopping_bag_outlined,
                message: 'Keranjang masih kosong.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                children: [
                  for (final line in cart.lines) ...[
                    _CartLine(product: line.$1, qty: line.$2),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 8),
                  TeaCard(
                    child: Column(
                      children: [
                        ValueLine(
                          'Subtotal (${cart.count} botol)',
                          rupiah(cart.subtotal),
                        ),
                        if (rate > 0) ...[
                          const Divider(),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: ktm,
                            onChanged: (v) => setState(() => ktm = v),
                            title: const Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Diskon KTM',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 4),
                                Tooltip(
                                  message: 'Diskon berlaku per botol untuk pelanggan KTM.',
                                  child: Icon(
                                    Icons.info_outline,
                                    size: 14,
                                    color: Tea.muted,
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Text(
                              '${rupiah(rate)} per botol',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          ),
                          if (ktm)
                            ValueLine(
                              'Diskon KTM',
                              '−${rupiah(cart.subtotal - total)}',
                              color: Tea.green,
                            ),
                        ],
                        const Divider(),
                        ValueLine('Total', rupiah(total), strong: true),
                      ],
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: cart.count == 0
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  onPressed: widget.profile['id'] is String
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => Checkout(
                              widget.api,
                              cart,
                              widget.profile,
                              initialKtm: ktm,
                            ),
                          ),
                        )
                      : null,
                  child: const Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Text(
                            'Lanjutkan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({required this.product, required this.qty});
  final Product product;
  final int qty;
  @override
  Widget build(BuildContext context) {
    final cart = context.read<Cart>();
    return TeaCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        children: [
          const ProductThumb(size: 44),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${rupiah(product.price)} × $qty',
                  style: const TextStyle(fontSize: 11.5, color: Tea.muted),
                ),
              ],
            ),
          ),
          _StepButton(
            tooltip: 'Kurangi ${product.name}',
            icon: Icons.remove,
            onPressed: () => cart.change(product, -1),
          ),
          SizedBox(
            width: 24,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _StepButton(
            tooltip: 'Tambah ${product.name}',
            icon: Icons.add,
            filled: true,
            onPressed: product.stock == null || qty < product.stock!
                ? () => cart.change(product, 1)
                : null,
          ),
        ],
      ),
    );
  }
}
