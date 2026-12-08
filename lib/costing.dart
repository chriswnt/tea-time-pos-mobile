import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'records.dart';

const ingredientFields = [
  InputSpec('name', 'Nama bahan'),
  InputSpec('base_unit', 'Satuan dasar (g/ml/pcs)', units: true),
  InputSpec('purchase_price', 'Harga beli (Rp)', number: true),
  InputSpec('purchase_quantity', 'Isi dalam satuan dasar', decimal: true),
];

class Recipes extends StatefulWidget {
  const Recipes(this.api, this.product, {super.key, required this.write});
  final Json product;
  final BusinessApi api;
  final bool write;
  @override
  State<Recipes> createState() => _RecipesState();
}

class _RecipesState extends State<Recipes> {
  String get path =>
      "products/${Uri.encodeComponent(widget.product['id'].toString())}/recipes";
  Future<void> action(Json row, VoidCallback refresh) async {
    final id = Uri.encodeComponent(row['id'].toString());
    try {
      final calc = await widget.api.request(
        'POST',
        'recipes/$id/calculate',
        body: {},
      );
      if (calc is! Json || !mounted) return;
      final approve = await showDialog<bool>(
        useRootNavigator: false,
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Tinjau HPP'),
          content: Text(
            'HPP per botol: ${rupiah(calc['unit_cost'])}\nHPP berlaku setelah persetujuan server.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Kembali'),
            ),
            FilledButton(
              onPressed: calc['can_approve'] == true && calc['unit_cost'] is num
                  ? () => Navigator.pop(ctx, true)
                  : null,
              child: const Text('Setujui HPP'),
            ),
          ],
        ),
      );
      if (approve == true && mounted) {
        await widget.api.request(
          'POST',
          'recipes/$id/approve',
          body: {if (calc['version'] != null) 'version': calc['version']},
        );
        if (mounted) refresh();
      }
    } on ApiError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${widget.product['name']} · Resep')),
    body: DataView(
      api: widget.api,
      load: () => widget.api.request('GET', path),
      builder: (data, refresh) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.write)
            FilledButton(
              onPressed: () async {
                final saved = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecipeDraft(widget.api, path),
                  ),
                );
                if (saved == true && mounted) refresh();
              },
              child: const Text('Buat draf resep'),
            ),
          if (data is! List || data.isEmpty)
            const Text('Belum ada versi resep.'),
          if (data is List)
            for (final row in data.whereType<Json>())
              ListTile(
                title: Text(
                  'Versi ${row['version'] ?? '—'} · ${row['status'] ?? '—'}',
                ),
                subtitle: Text(
                  '${rupiah(row['unit_cost'])} · ${row['effective_date'] ?? 'Tanggal belum tersedia'}',
                ),
                trailing: widget.write && row['status'] == 'DRAFT' && row['id'] is String && row['items'] is List
                    ? IconButton(tooltip: 'Ubah draf', icon: const Icon(Icons.edit_outlined),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => RecipeDraft(widget.api, 'recipes/${Uri.encodeComponent(row['id'])}', draft: row),
                        )))
                    : null,
                onTap: widget.write && row['status'] == 'DRAFT'
                    ? () => action(row, refresh)
                    : null,
              ),
        ],
      ),
    ),
  );
}

class RecipeDraft extends StatefulWidget {
  const RecipeDraft(this.api, this.path, {super.key, this.draft});
  final Json? draft;
  final BusinessApi api;
  final String path;
  @override
  State<RecipeDraft> createState() => _RecipeDraftState();
}

class _RecipeDraftState extends State<RecipeDraft> {
  final items = <Json>[];
  num? yieldQty, qty;
  Json? selected;
  bool busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    if (draft != null) {
      yieldQty = draft['yield_qty'] as num?;
      items.addAll((draft['items'] as List).whereType<Json>().map(Json.of));
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Draf resep')),
    body: DataView(
      load: () =>
          widget.api.request('GET', 'ingredients', query: {'limit': '100'}),
      builder: (data, refresh) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            initialValue: yieldQty?.toString(),
            decoration: const InputDecoration(labelText: 'Hasil batch (botol)'),
            keyboardType: TextInputType.number,
            onChanged: (s) => setState(() => yieldQty = int.tryParse(s)),
          ),
          DropdownButton<Json>(
            value: selected,
            isExpanded: true,
            hint: const Text('Pilih bahan'),
            items: [
              if (data is List)
                for (final row in data.whereType<Json>())
                  DropdownMenuItem(
                    value: row,
                    child: Text('${row['name']} (${row['base_unit']})'),
                  ),
            ],
            onChanged: (v) => setState(() => selected = v),
          ),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Jumlah dalam satuan dasar',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (s) =>
                setState(() => qty = num.tryParse(s.replaceAll(',', '.'))),
          ),
          OutlinedButton(
            onPressed:
                selected == null ||
                    qty == null ||
                    !qty!.isFinite ||
                    qty! <= 0 ||
                    items.any((v) => v['ingredient_id'] == selected!['id'])
                ? null
                : () => setState(
                    () => items.add({
                      'ingredient_id': selected!['id'],
                      'qty': qty,
                      'unit': selected!['base_unit'],
                      'name': selected!['name'],
                    }),
                  ),
            child: const Text('Tambah bahan'),
          ),
          for (final row in items)
            ListTile(
              title: Text('${row['name']} · ${row['qty']} ${row['unit']}'),
              trailing: IconButton(
                tooltip: 'Hapus baris',
                onPressed: busy
                    ? null
                    : () => setState(() => items.remove(row)),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ),
          if (error != null) Text(error!),
          FilledButton(
            onPressed: busy || items.isEmpty || (yieldQty ?? 0) <= 0
                ? null
                : () async {
                    setState(() => busy = true);
                    try {
                      await widget.api.request(
                        widget.draft == null ? 'POST' : 'PATCH',
                        widget.path,
                        body: {
                          if (widget.draft?['version'] != null) 'version': widget.draft!['version'],
                          'yield_qty': yieldQty,
                          'items': [
                            for (final row in items)
                              {
                                'ingredient_id': row['ingredient_id'],
                                'qty': row['qty'],
                                'unit': row['unit'],
                              },
                          ],
                        },
                      );
                      if (context.mounted) Navigator.pop(context, true);
                    } on ApiError catch (e) {
                      if (mounted) setState(() => error = e.message);
                    } finally {
                      if (mounted) setState(() => busy = false);
                    }
                  },
            child: const Text('Simpan draf'),
          ),
        ],
      ),
    ),
  );
}

class Pricing extends StatefulWidget {
  const Pricing({super.key});
  @override
  State<Pricing> createState() => _PricingState();
}

class _PricingState extends State<Pricing> {
  final amounts = <int?>[null, null, 0, 0];
  @override
  Widget build(BuildContext context) {
    final ready = amounts.every((v) => v != null && v >= 0);
    final revenue = (amounts[0] ?? 0) - (amounts[2] ?? 0);
    final contribution = revenue - (amounts[1] ?? 0) - (amounts[3] ?? 0);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Simulasi, belum termasuk biaya tetap'),
        for (final e in [
          'Harga jual',
          'HPP',
          'Diskon',
          'Komisi',
        ].asMap().entries)
          TextFormField(
            initialValue: amounts[e.key]?.toString(),
            decoration: InputDecoration(labelText: e.value),
            keyboardType: TextInputType.number,
            onChanged: (s) => setState(() => amounts[e.key] = int.tryParse(s)),
          ),
        if (ready) ...[
          Text('Pendapatan: ${rupiah(revenue)}'),
          Text('Kontribusi: ${rupiah(contribution)}'),
          Text(
            'Margin: ${revenue > 0 ? "${(100 * contribution / revenue).toStringAsFixed(1)}%" : "Tidak tersedia"}',
          ),
          Text(
            'Harga impas variabel: ${rupiah(amounts[1]! + amounts[2]! + amounts[3]!)}',
          ),
          if (contribution < 0) const Text('Kontribusi per botol negatif.'),
        ],
      ],
    );
  }
}
