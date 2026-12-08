import 'package:flutter/material.dart';

import 'api.dart';
import 'costing.dart';
import 'data_view.dart';
import 'records.dart';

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
          return const Center(child: Text('Produk tidak tersedia.'));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Icon(Icons.local_drink_outlined, size: 48),
            Text(
              '${p['name']}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(rupiah(p['selling_price'])),
            Text(
              p['is_active'] == true
                  ? 'Aktif'
                  : p['is_active'] == false
                  ? 'Nonaktif'
                  : 'Status belum tersedia',
            ),
            if (p['sku'] != null)
              ListTile(title: const Text('SKU'), subtitle: Text('${p['sku']}')),
            if (p['size_ml'] != null)
              ListTile(
                title: const Text('Volume'),
                subtitle: Text("${p['size_ml']} ml"),
              ),
            ListTile(
              title: const Text('Stok tersedia'),
              subtitle: Text(
                "${p['available_stock'] ?? 'Belum dikonfigurasi'}",
              ),
            ),
            if (recipes)
              ListTile(
                title: const Text('HPP aktif'),
                subtitle: Text(
                  p['active_hpp'] == null
                      ? 'Belum disetujui'
                      : rupiah(p['active_hpp']),
                ),
              ),
            if (recipes)
              OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Recipes(api, p, write: editRecipe),
                  ),
                ),
                child: const Text('Resep dan riwayat HPP'),
              ),
            if (edit)
              FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        RecordEditor(api, 'products', productFields, p),
                  ),
                ),
                child: const Text('Ubah produk'),
              ),
          ],
        );
      },
    ),
  );
}

class SettingsView extends StatelessWidget {
  const SettingsView(this.api, {super.key});
  final BusinessApi api;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pengaturan bisnis')),
    body: DataView(
      api: api,
      load: () => api.request('GET', 'settings'),
      builder: (data, refresh) => ListView(
        children: [
          for (final entry in const {
            'business_name': 'Nama usaha',
            'timezone': 'Zona waktu',
            'ktm_discount_per_unit': 'Diskon KTM per botol',
          }.entries)
            ListTile(
              title: Text(entry.value),
              subtitle: Text(
                data is Json && data[entry.key] != null
                    ? entry.key == 'ktm_discount_per_unit'
                          ? rupiah(data[entry.key])
                          : data[entry.key].toString()
                    : 'Belum dikonfigurasi',
              ),
            ),
          TextButton(onPressed: refresh, child: const Text('Muat ulang')),
        ],
      ),
    ),
  );
}
