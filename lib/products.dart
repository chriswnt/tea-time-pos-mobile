import 'list_filters.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'product_detail.dart';
import 'records.dart';
import 'staff.dart';
import 'ui/tea_design.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.api, required this.staff});
  final BusinessApi api;
  final Staff staff;
  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String search = '';
  final query = TextEditingController();
  Map<String, String> filters = {};
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  void reset() {
    query.clear();
    setState(() {
      search = '';
      filters = {};
    });
  }

  Future<void> openFilters() async {
    final next = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(builder: (_) => ListFilters('products', filters)),
    );
    if (mounted && next != null) setState(() => filters = next);
  }

  int version = 0;
  bool get write =>
      widget.staff.role == 'owner' && widget.staff.can('products.write');

  Future<List<Json>> load() async {
    final result = <Json>[];
    for (int page = 1; ; page++) {
      final rows = await widget.api.request(
        'GET',
        'products',
        query: {'page': '$page', 'limit': '100'},
      );
      if (rows is! List) throw const FormatException();
      result.addAll(rows.whereType<Json>());
      if (rows.length < 100) return result;
    }
  }

  Future<void> add() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            RecordEditor(widget.api, 'products', productFields, null),
      ),
    );
    if (changed == true && mounted) setState(() => version++);
  }

  void open(Json row) {
    if (row['id'] is! String) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetail(
          widget.api,
          row['id'].toString(),
          edit: write,
          recipes: widget.staff.can('recipes.read'),
          editRecipe: widget.staff.can('recipes.write'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produk')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: TeaSearchFilterBar(
                controller: query,
                hint: 'Cari produk atau SKU...',
                onChanged: (s) =>
                    setState(() => search = s.trim().toLowerCase()),
                onFilter: openFilters,
                filterCount: filters.length,
              ),
            ),
            Expanded(
              child: DataView(
                api: widget.api,
                key: ValueKey(version),
                load: load,
                builder: (data, refresh) {
                  final rows = (data is List ? data : const [])
                      .whereType<Json>()
                      .where((row) {
                        final name = '${row['name'] ?? ''}';
                        final sku = '${row['sku'] ?? ''}';
                        if (filters.containsKey('status') &&
                            (row['is_active'] != false) !=
                                (filters['status'] == 'active')) {
                          return false;
                        }
                        return '$name $sku'.toLowerCase().contains(search);
                      })
                      .toList();
                  if (rows.isEmpty) {
                    final filtered = search.isNotEmpty || filters.isNotEmpty;
                    return TeaRefreshEmpty(
                      onRefresh: () async => refresh(),
                      icon: Icons.inventory_2_outlined,
                      title: filtered
                          ? 'Tidak ada produk yang cocok'
                          : 'Belum ada produk',
                      message: filtered ? 'Coba nama, SKU, atau status lain.' : 'Daftar ini menampilkan produk beserta harga dan stoknya.',
                      action: filtered
                          ? FilledButton.icon(
                              onPressed: reset,
                              icon: const Icon(Icons.filter_alt_off_outlined),
                              label: const Text('Reset pencarian dan filter'),
                            )
                          : write
                          ? FilledButton.icon(
                              onPressed: add,
                              icon: const Icon(Icons.add),
                              label: const Text('Tambah Produk'),
                            )
                          : null,
                    );
                  }
                  return Column(
                    children: [
                      Expanded(
                        child: RefreshIndicator(
                          color: Tea.brown,
                          onRefresh: () async => refresh(),
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                            itemCount: rows.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final row = rows[index];
                              final active = row['is_active'] != false;
                              final stock = row['available_stock'];
                              final subtitle = [
                                if (row['sku'] != null &&
                                    '${row['sku']}'.isNotEmpty)
                                  'SKU ${row['sku']}',
                                if (stock != null) 'Stok $stock',
                              ].join(' · ');
                              return TeaCard(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  10,
                                  10,
                                  10,
                                ),
                                onTap: () => open(row),
                                child: Row(
                                  children: [
                                    const ProductThumb(size: 48),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  '${row['name'] ?? 'Tanpa nama'}',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              if (!active) ...[
                                                const SizedBox(width: 6),
                                                const TeaPill(
                                                  'Nonaktif',
                                                  tone: TeaTone.neutral,
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            rupiah(row['selling_price']),
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: Tea.brownSoft,
                                            ),
                                          ),
                                          if (subtitle.isNotEmpty)
                                            Text(
                                              subtitle,
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                color: Tea.muted,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      size: 20,
                                      color: Tea.muted,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      if (write)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TeaListFab(
                              'Tambah Produk',
                              add,
                              tooltip: 'Tambah produk',
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
