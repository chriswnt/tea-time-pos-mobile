import 'package:flutter/material.dart';

import 'api.dart';
import 'costing.dart';
import 'data_view.dart';
import 'records.dart';
import 'ui/tea_design.dart';

class ProductDetail extends StatelessWidget {
  const ProductDetail(
    this.api,
    this.id, {
    super.key,
    required this.edit,
    required this.recipes,
    required this.editRecipe,
  });
  final BusinessApi api;
  final String id;
  final bool edit, recipes, editRecipe;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail produk')),
    body: DataView(
      api: api,
      load: () => api.request('GET', 'products/${Uri.encodeComponent(id)}'),
      builder: (p, reload) {
        if (p is! Json) {
          return const TeaEmpty(message: 'Produk tidak tersedia.');
        }
        final active = p['is_active'] != false;
        return RefreshIndicator(
          color: Tea.brown,
          onRefresh: () async => reload(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              TeaCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const ProductThumb(size: 68),
                    const SizedBox(height: 12),
                    Text(
                      '${p['name']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rupiah(p['selling_price']),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Tea.brown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TeaPill(
                      active ? 'Aktif' : 'Nonaktif',
                      tone: active ? TeaTone.success : TeaTone.neutral,
                    ),
                  ],
                ),
              ),
              const SectionHeader('Informasi Produk'),
              TeaCard(
                child: Column(
                  children: [
                    if (p['sku'] != null) ValueLine('SKU', '${p['sku']}'),
                    if (p['size_ml'] != null)
                      ValueLine('Volume', '${p['size_ml']} ml'),
                    if (p['category'] != null)
                      ValueLine('Kategori', '${p['category']}'),
                    ValueLine(
                      'Stok tersedia',
                      '${p['available_stock'] ?? 'Belum dikonfigurasi'}',
                    ),
                    if (recipes)
                      ValueLine(
                        'HPP aktif',
                        p['active_hpp'] == null
                            ? 'Belum disetujui'
                            : rupiah(p['active_hpp']),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (recipes)
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Recipes(api, p, write: editRecipe),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: const Text('Resep dan Riwayat HPP'),
                ),
              if (edit) ...[
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RecordEditor(api, 'products', productFields, p),
                    ),
                  ),
                  child: const Text('Ubah Produk'),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}
