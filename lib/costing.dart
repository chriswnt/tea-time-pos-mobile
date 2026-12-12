import 'ui/tea_form.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'records.dart';
import 'ui/tea_design.dart';

const ingredientFields = [
  InputSpec('name', 'Nama bahan'),
  InputSpec('base_unit', 'Satuan dasar (g/ml/pcs)', units: true),
  InputSpec('purchase_price', 'Harga beli (Rp)', number: true),
  InputSpec('purchase_quantity', 'Isi dalam satuan dasar', decimal: true),
];

const backendIngredientFields = [
  InputSpec('name', 'Nama bahan'),
  InputSpec(
    'type',
    'Jenis',
    options: {'RAW': 'Bahan baku', 'PACKAGING': 'Kemasan'},
  ),
  InputSpec('base_unit', 'Satuan dasar (g/ml/pcs)', units: true),
  InputSpec('purchase_price', 'Harga beli (Rp)', number: true),
  InputSpec('package_qty', 'Isi kemasan', decimal: true),
  InputSpec('package_unit', 'Satuan kemasan'),
  InputSpec(
    'conversion_factor',
    'Faktor konversi ke satuan dasar',
    decimal: true,
    optional: true,
  ),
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
  int version = 0;
  bool _empty = true;
  void _syncEmpty(bool empty) {
    if (_empty == empty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _empty = empty);
    });
  }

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
          body: {
            if (calc['version'] != null) 'version': calc['version'],
            if (calc['revision'] != null) 'expected_revision': calc['revision'],
            if (calc['proposed_hpp'] != null)
              'proposed_hpp': calc['proposed_hpp'],
            if (calc['calculation_fingerprint'] != null)
              'expected_fingerprint': calc['calculation_fingerprint'],
          },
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

  Future<void> openDraft([Json? draft]) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeDraft(
          widget.api,
          draft == null
              ? path
              : 'recipes/${Uri.encodeComponent(draft['id'].toString())}',
          draft: draft,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Resep Produksi')),
    floatingActionButton: widget.write && !_empty
        ? TeaListFab('Buat Resep', openDraft, tooltip: 'Buat resep')
        : null,
    body: DataView(
      key: ValueKey(version),
      api: widget.api,
      load: () => widget.api.request('GET', path),
      builder: (data, refresh) {
        final rows = (data is List ? data : const [])
            .whereType<Json>()
            .toList();
        _syncEmpty(rows.isEmpty);
        final approved = rows.where((r) => r['status'] == 'APPROVED').toList();
        final current = approved.isNotEmpty
            ? approved.first
            : (rows.isNotEmpty ? rows.first : null);
        final items = current?['items'] is List
            ? (current!['items'] as List).whereType<Json>().toList()
            : <Json>[];
        final hpp = current?['unit_cost'];
        Json? draft;
        for (final row in rows) {
          if (row['status'] == 'DRAFT' && row['id'] is String) {
            draft = row;
            break;
          }
        }
        if (current != null &&
            current['status'] == 'DRAFT' &&
            current['id'] is String) {
          draft = current;
        }
        return RefreshIndicator(
          color: Tea.brown,
          onRefresh: () async => refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
            children: [
              TeaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const ProductThumb(size: 46),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${widget.product['name']}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                current == null
                                    ? 'Resep belum tersedia'
                                    : '${rupiah(hpp)} per botol',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Tea.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (current != null)
                          TeaPill(
                            '${current['status'] ?? '—'}',
                            tone: current['status'] == 'APPROVED'
                                ? TeaTone.success
                                : TeaTone.warning,
                          ),
                      ],
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Komposisi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (items.isEmpty)
                      const Text(
                        'Komposisi bahan belum tersedia dari server.',
                        style: TextStyle(fontSize: 11.5, color: Tea.muted),
                      )
                    else
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item['ingredient_name'] ?? item['name'] ?? item['ingredient_id']}',
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ),
                              Text(
                                '${item['qty'] ?? '—'} ${item['unit'] ?? ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    if (current?['yield_qty'] != null) ...[
                      const Divider(height: 22),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Hasil batch',
                              style: TextStyle(fontSize: 12, color: Tea.muted),
                            ),
                          ),
                          Text(
                            '${current!['yield_qty']} botol',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (widget.write && draft != null)
                FilledButton.icon(
                  onPressed: () => openDraft(draft),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Resep'),
                ),
              if (widget.write && draft != null) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => action(draft!, refresh),
                  icon: const Icon(Icons.calculate_outlined, size: 18),
                  label: const Text('Hitung & Setujui HPP'),
                ),
              ],
              const SectionHeader('Versi Resep'),
              if (rows.isEmpty)
                TeaEmpty(
                  icon: Icons.menu_book_outlined,
                  title: 'Belum ada versi resep',
                  message: 'Komposisi bahan dan hasil perhitungan HPP akan tampil di sini.',
                  action: widget.write
                      ? FilledButton.icon(
                          onPressed: openDraft,
                          icon: const Icon(Icons.add),
                          label: const Text('Buat Resep'),
                        )
                      : null,
                )
              else
                TeaMenuGroup(
                  children: [
                    for (final row in rows)
                      TeaMenuRow(
                        icon: Icons.menu_book_outlined,
                        title: 'Versi ${row['version'] ?? '—'}',
                        subtitle:
                            '${rupiah(row['unit_cost'])} · ${row['effective_date'] ?? 'Tanggal belum tersedia'}',
                        badge: TeaPill(
                          '${row['status'] ?? '—'}',
                          tone: row['status'] == 'APPROVED'
                              ? TeaTone.success
                              : TeaTone.warning,
                        ),
                        trailing:
                            widget.write &&
                                row['status'] == 'DRAFT' &&
                                row['id'] is String &&
                                row['items'] is List
                            ? IconButton(
                                tooltip: 'Ubah draf',
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () => openDraft(row),
                              )
                            : null,
                        onTap: widget.write && row['status'] == 'DRAFT'
                            ? () => action(row, refresh)
                            : null,
                      ),
                  ],
                ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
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
                          if (widget.draft?['version'] != null)
                            'version': widget.draft!['version'],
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
        TeaFormCard(
          title: 'Parameter simulasi',
          icon: Icons.price_change_outlined,
          children: [
            const Text('Simulasi, belum termasuk biaya tetap'),
            for (final e in [
              'Harga jual',
              'HPP',
              'Diskon',
              'Komisi',
            ].asMap().entries)
              TeaFormField(
                e.value,
                TextFormField(
                  initialValue: amounts[e.key]?.toString(),

                  keyboardType: TextInputType.number,
                  onChanged: (s) =>
                      setState(() => amounts[e.key] = int.tryParse(s)),
                ),
              ),
          ],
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

class HppCalculator extends StatefulWidget {
  const HppCalculator({super.key, required this.api});
  final BusinessApi api;
  @override
  State<HppCalculator> createState() => _HppCalculatorState();
}

class _HppCalculatorState extends State<HppCalculator> {
  String? productId;
  Json? calculated;
  bool busy = false;
  String? error;

  Future<List<Json>> loadProducts() async {
    final rows = await widget.api.request(
      'GET',
      'products',
      query: {'page': '1', 'limit': '100'},
    );
    if (rows is! List) throw const FormatException();
    return rows.whereType<Json>().toList();
  }

  Future<void> calculate(Json row) async {
    if (busy || row['id'] is! String) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await widget.api.request(
        'POST',
        'recipes/${Uri.encodeComponent(row['id'].toString())}/calculate',
        body: {},
      );
      if (result is Json) {
        setState(() => calculated = result);
      } else {
        setState(() => error = 'Hasil perhitungan tidak dikenali.');
      }
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hitung HPP')),
    body: DataView(
      api: widget.api,
      load: loadProducts,
      builder: (data, reload) {
        final rows = (data is List ? data : const [])
            .whereType<Json>()
            .where((p) => p['id'] is String)
            .toList();
        if (productId == null && rows.isNotEmpty) {
          final first = rows.first['id'].toString();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => productId = first);
          });
        }
        Widget layout({
          Widget? result,
          Widget? action,
          Future<void> Function()? onRefresh,
        }) => Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: Tea.brown,
                onRefresh: onRefresh ?? () async => reload(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    TeaFormCard(
                      title: 'Pilihan produk',
                      icon: Icons.calculate_outlined,
                      children: [
                        TeaFormField(
                          'Produk',
                          DropdownButtonFormField<String>(
                            initialValue: productId,
                            isExpanded: true,

                            hint: const Text('Pilih produk'),
                            items: [
                              for (final row in rows)
                                DropdownMenuItem(
                                  value: row['id'].toString(),
                                  child: Text('${row['name'] ?? 'Produk'}'),
                                ),
                            ],
                            onChanged: (value) => setState(() {
                              productId = value;
                              calculated = null;
                              error = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                    if (rows.isEmpty)
                      const Text('Belum ada produk yang dapat dihitung.'),
                    if (result != null) ...[const SizedBox(height: 14), result],
                  ],
                ),
              ),
            ),
            ?action,
          ],
        );
        if (productId == null) return layout();
        return DataView(
          api: widget.api,
          placeholderBuilder: (child) => layout(result: child),
          key: ValueKey(productId),
          load: () => widget.api.request(
            'GET',
            'products/${Uri.encodeComponent(productId!)}/recipes',
          ),
          builder: (data, refresh) {
            final recipes = (data is List ? data : const [])
                .whereType<Json>()
                .toList();
            if (recipes.isEmpty) {
              return layout(
                result: const TeaEmpty(
                  icon: Icons.menu_book_outlined,
                  message: 'Belum ada resep untuk produk ini.',
                ),
                onRefresh: () async => refresh(),
              );
            }
            final approved = recipes
                .where((r) => r['status'] == 'APPROVED')
                .toList();
            final row = approved.isNotEmpty ? approved.first : recipes.first;
            final items = row['items'] is List
                ? (row['items'] as List).whereType<Json>().toList()
                : <Json>[];
            final unitCost = calculated?['unit_cost'] ?? row['unit_cost'];
            final yieldQty = row['yield_qty'];
            final totalCost =
                calculated?['total_cost'] ??
                row['total_cost'] ??
                (unitCost is num && yieldQty is num
                    ? unitCost * yieldQty
                    : null);
            return layout(
              result: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TeaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'HPP per botol',
                          style: TextStyle(fontSize: 11.5, color: Tea.muted),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            unitCost is num ? rupiah(unitCost) : '—',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Divider(height: 24),
                        ValueLine(
                          'Total bahan baku',
                          totalCost is num ? rupiah(totalCost) : '—',
                        ),
                        ValueLine(
                          'Hasil batch',
                          yieldQty is num ? '$yieldQty botol' : '—',
                        ),
                        ValueLine(
                          'Status resep',
                          '${row['status'] ?? 'Belum tersedia'}',
                        ),
                        if (items.isNotEmpty) ...[
                          const Divider(height: 24),
                          const Text(
                            'Rincian bahan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          for (final item in items)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item['ingredient_name'] ?? item['name'] ?? item['ingredient_id']}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Text(
                                    '${item['qty'] ?? '—'} ${item['unit'] ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        if (error != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            error!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Tea.red,
                            ),
                          ),
                        ],
                        if (calculated?['can_approve'] == true)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'HPP sudah dapat disetujui dari halaman resep.',
                              style: TextStyle(fontSize: 11, color: Tea.green),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              onRefresh: () async => refresh(),
              action: row['status'] == 'DRAFT' && row['id'] is String
                  ? TeaFormAction(
                      busy ? 'Menghitung...' : 'Hitung HPP',
                      busy ? null : () => calculate(row),
                      icon: Icons.calculate_outlined,
                    )
                  : null,
            );
          },
        );
      },
    ),
  );
}
