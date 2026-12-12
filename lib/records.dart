import 'ui/tea_form.dart';

import 'dart:async';
import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'list_filters.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';
import 'ui/tea_design.dart';

class InputSpec {
  const InputSpec(
    this.key,
    this.label, {
    this.number = false,
    this.optional = false,
    this.positive = false,
    this.decimal = false,
    this.units = false,
    this.options,
  });
  final Map<String, String>? options;
  final String key, label;
  final bool number, optional, positive, decimal, units;
  String? validate(String value) {
    if (value.trim().isEmpty) return optional ? null : 'Wajib diisi.';
    if (units && !const {'g', 'ml', 'pcs'}.contains(value.trim())) {
      return 'Gunakan g, ml, atau pcs.';
    }
    if (decimal) {
      final n = num.tryParse(value.trim().replaceAll(',', '.'));
      if (n == null || !n.isFinite || n <= 0) {
        return 'Masukkan jumlah lebih dari nol.';
      }
    }
    if (positive && (int.tryParse(value.trim()) ?? 0) <= 0) {
      return 'Nilai harus lebih dari nol.';
    }
    if (number && (int.tryParse(value.trim()) ?? -1) < 0) {
      return 'Gunakan bilangan bulat positif atau nol.';
    }
    return null;
  }
}

class Records extends StatefulWidget {
  const Records(
    this.api,
    this.path,
    this.fields, {
    super.key,
    required this.write,
    this.detail,
    this.editable,
    this.createPage,
  });
  final BusinessApi api;
  final String path;
  final List<InputSpec> fields;
  final bool write;
  final WidgetBuilder? createPage;
  final bool Function(Json)? editable;
  final Widget Function(Json)? detail;
  @override
  State<Records> createState() => _RecordsState();
}

class _RecordsState extends State<Records> {
  Map<String, String> filters = {};
  final search = TextEditingController();
  String q = '';
  Timer? timer;
  int version = 0, page = 1;
  @override
  void dispose() {
    timer?.cancel();
    search.dispose();
    super.dispose();
  }

  Future<void> edit([Json? item]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (ctx) => item == null && widget.createPage != null
            ? widget.createPage!(ctx)
            : RecordEditor(widget.api, widget.path, widget.fields, item),
      ),
    );
    if (mounted && changed == true) setState(() => version++);
  }

  IconData get icon => switch (widget.path) {
    'sales' => Icons.receipt_long_outlined,
    'inventory' => Icons.inventory_2_outlined,
    'purchases' => Icons.local_shipping_outlined,
    'production' => Icons.precision_manufacturing_outlined,
    'expenses' => Icons.receipt_outlined,
    'ingredients' => Icons.grain_outlined,
    'members' => Icons.groups_outlined,
    'capital' => Icons.savings_outlined,
    'cash/movements' => Icons.swap_horiz,
    _ => Icons.description_outlined,
  };

  TeaTone tone(String status) => switch (status) {
    'POSTED' || 'APPROVED' || 'COMPLETED' => TeaTone.success,
    'DRAFT' || 'PENDING' => TeaTone.warning,
    'VOID' || 'REVERSED' || 'CANCELLED' => TeaTone.danger,
    _ => TeaTone.neutral,
  };

  String date(dynamic value) {
    final raw = '${value ?? ''}';
    final parsed = DateTime.tryParse(raw);
    return parsed == null ? raw : tanggalPendek(parsed);
  }

  String valueOf(InputSpec field, dynamic value) {
    if (value is num &&
        (field.key.contains('amount') ||
            field.key.contains('total') ||
            field.key.contains('price'))) {
      return rupiah(value);
    }
    if (field.key.contains('date')) return date(value);
    return '$value';
  }

  String subtitleFor(Json row) => switch (widget.path) {
    'inventory' =>
      '${row['balance'] ?? '—'} ${row['unit'] ?? ''} · ${row['tracking_status'] ?? 'Status belum tersedia'}',
    'purchases' =>
      '${date(row['business_date'])} · ${rupiah(row['total'])} · ${row['payment_status'] ?? 'Status belum tersedia'}',
    'production' =>
      '${date(row['business_date'])} · ${row['good_qty'] ?? '—'} botol layak jual',
    'sales' =>
      '${rupiah(row['net_total'])} · ${row['payment_method'] ?? 'Pembayaran belum tersedia'}',
    'expenses' => '${rupiah(row['amount'])} · ${date(row['business_date'])}',
    'ingredients' =>
      '${rupiah(row['purchase_price'])} / ${row['package_qty'] ?? row['purchase_quantity'] ?? '—'} ${row['package_unit'] ?? row['base_unit'] ?? ''}',
    'capital' => '${date(row['business_date'])} · ${rupiah(row['amount'])}',
    'cash/movements' =>
      '${date(row['business_date'])} · ${row['account_name'] ?? 'Akun'}',
    'inventory/movements' =>
      '${row['type'] ?? 'Mutasi'} · ${row['delta'] ?? '—'} ${row['unit'] ?? ''} · ${row['source_reference'] ?? ''}',
    'members' => '${row['status'] ?? 'Status belum tersedia'}',
    _ =>
      widget.fields
          .skip(1)
          .where((f) => row[f.key] != null)
          .map((f) => '${f.label}: ${valueOf(f, row[f.key])}')
          .join(' · '),
  };

  static const labels = {
    'purchases': (
      'catatan pembelian',
      'Buat Pembelian',
      'Cari pemasok atau nomor pembelian...',
      'Pembelian bahan dan status penerimaannya akan tampil di sini.',
    ),
    'expenses': (
      'catatan pengeluaran',
      'Tambah Pengeluaran',
      'Cari keterangan pengeluaran...',
      'Pengeluaran operasional yang dicatat akan tampil di sini.',
    ),
    'sales': (
      'transaksi penjualan',
      '',
      'Cari nomor nota transaksi...',
      'Transaksi yang selesai di kasir akan tampil di sini.',
    ),
    'ingredients': (
      'bahan baku',
      'Tambah Bahan',
      'Cari nama bahan baku...',
      'Bahan yang terdaftar dapat digunakan dalam resep dan pembelian.',
    ),
    'members': (
      'anggota modal',
      'Tambah Anggota',
      'Cari nama anggota...',
      'Daftar ini menampilkan anggota yang terdaftar untuk setoran modal.',
    ),
    'capital': (
      'setoran modal',
      'Catat Setoran Modal',
      '',
      'Setoran dari anggota akan tampil di sini.',
    ),
    'inventory': (
      'data persediaan',
      '',
      'Cari nama barang...',
      'Saldo stok bahan dan produk akan tampil di sini.',
    ),
    'inventory/movements': (
      'mutasi stok',
      '',
      '',
      'Perubahan jumlah stok akan tampil di sini.',
    ),
    'cash/movements': (
      'mutasi kas',
      '',
      '',
      'Arus kas masuk dan keluar akan tampil di sini.',
    ),
    'production': (
      'catatan produksi',
      'Buat Draf Produksi',
      '',
      'Batch dan hasil produksi akan tampil di sini.',
    ),
    'products': (
      'produk',
      'Tambah Produk',
      'Cari produk atau SKU...',
      'Produk yang terdaftar akan tampil di sini.',
    ),
  };

  void resetSearch() {
    timer?.cancel();
    search.clear();
    setState(() {
      q = '';
      filters = {};
      page = 1;
      version++;
    });
  }

  Future<void> openFilters() async {
    final next = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(builder: (_) => ListFilters(widget.path, filters)),
    );
    if (mounted && next != null) {
      setState(() {
        filters = next;
        page = 1;
        version++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final (noun, createLabel, hint, description) =
        labels[widget.path] ??
        (
          'data',
          'Tambah Data',
          'Cari data...',
          'Catatan yang tersimpan akan tampil di sini.',
        );
    final canCreate = widget.write || widget.createPage != null;
    final filterable = const {
      'sales',
      'expenses',
      'products',
      'purchases',
      'production',
      'capital',
      'cash/movements',
      'inventory/movements',
    }.contains(widget.path);
    final filtered = q.isNotEmpty || filters.isNotEmpty;

    return Column(
      children: [
        if (hint.isNotEmpty || filterable)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: TeaSearchFilterBar(
              controller: search,
              hint: hint,
              onChanged: (v) {
                timer?.cancel();
                timer = Timer(
                  const Duration(milliseconds: 300),
                  () => setState(() {
                    q = v.trim();
                    page = 1;
                  }),
                );
              },
              onFilter: filterable ? openFilters : null,
              filterCount: filters.length,
            ),
          ),
        Expanded(
          child: DataView(
            api: widget.api,
            key: ValueKey((q, version, page)),
            load: () => widget.api.readPage(widget.path, page, 20, {
              if (q.isNotEmpty) 'q': q,
              ...filters,
            }),
            builder: (data, refresh) {
              final (rows, hasNext) = data as (List<Json>, bool);
              if (rows.isEmpty) {
                return TeaRefreshEmpty(
                  onRefresh: () async => refresh(),
                  icon: icon,
                  title: filtered
                      ? 'Tidak ada hasil yang cocok'
                      : 'Belum ada $noun',
                  message: filtered
                      ? 'Coba kata kunci lain atau hapus filter.'
                      : description,
                  action: page > 1 && !filtered
                      ? FilledButton.icon(
                          onPressed: () => setState(() => page = 1),
                          icon: const Icon(Icons.first_page),
                          label: const Text('Kembali ke halaman pertama'),
                        )
                      : filtered
                      ? FilledButton.icon(
                          onPressed: resetSearch,
                          icon: const Icon(Icons.filter_alt_off_outlined),
                          label: const Text('Reset pencarian dan filter'),
                        )
                      : canCreate
                      ? FilledButton.icon(
                          onPressed: () => edit(),
                          icon: const Icon(Icons.add),
                          label: Text(createLabel),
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
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                        itemCount: rows.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final row = rows[i];
                          final subtitle = subtitleFor(row);
                          final status = row['status'];
                          return TeaCard(
                            padding: EdgeInsets.zero,
                            child: ListTile(
                              leading: TeaIcon(icon, size: 38),
                              title: Text(
                                '${row[widget.fields.first.key] ?? 'Tanpa nama'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: subtitle.isEmpty
                                  ? null
                                  : Text(
                                      subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (status != null)
                                    TeaPill('$status', tone: tone('$status')),
                                  if (widget.write &&
                                      (widget.editable?.call(row) ?? true))
                                    IconButton(
                                      tooltip: 'Ubah',
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                      ),
                                      onPressed: () => edit(row),
                                    ),
                                ],
                              ),
                              onTap: widget.detail == null
                                  ? null
                                  : () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => widget.detail!(row),
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  if (page > 1 || hasNext)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            tooltip: 'Sebelumnya',
                            onPressed: page > 1
                                ? () => setState(() => page--)
                                : null,
                            icon: const Icon(Icons.chevron_left, size: 20),
                          ),
                          Text(
                            'Halaman $page',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Tea.muted,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Berikutnya',
                            onPressed: hasNext
                                ? () => setState(() => page++)
                                : null,
                            icon: const Icon(Icons.chevron_right, size: 20),
                          ),
                        ],
                      ),
                    ),
                  if (canCreate)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TeaListFab(
                          createLabel,
                          () => edit(),
                          tooltip: createLabel,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class RecordEditor extends StatefulWidget implements TeaRoutePage {
  const RecordEditor(
    this.api,
    this.path,
    this.fields,
    this.item, {
    super.key,
    this.confirmation,
    this.embedded = false,
  });
  final bool embedded;
  final String? confirmation;
  final BusinessApi api;
  final String path;
  final List<InputSpec> fields;
  final Json? item;
  @override
  State<RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends State<RecordEditor> {
  final form = GlobalKey<FormState>();
  final values = <String, dynamic>{};
  String? lastPayload, operationKey;
  bool busy = false, dirty = false;
  late bool active = widget.item?['is_active'] != false;
  String? error;
  String get title {
    final noun = switch (widget.path) {
      'products' => 'Produk',
      'ingredients' => 'Bahan',
      'expenses' => 'Pengeluaran',
      'members' => 'Anggota',
      'capital' => 'Setoran Modal',
      'users' => 'Staf',
      'purchases' => 'Pembelian',
      _ when widget.path.endsWith('/payments') => 'Pembayaran',
      _ => 'Data',
    };
    return '${widget.item == null ? 'Tambah' : 'Ubah'} $noun';
  }

  Future<bool> confirm(String message) async =>
      await showDialog<bool>(
        useRootNavigator: false,
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ya, lanjutkan'),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> save({bool delete = false}) async {
    if (busy) return;
    if (delete) {
      if (!await confirm(
        'Hapus data ini? Server akan memeriksa riwayat pemakaian.',
      )) {
        return;
      }
    } else {
      if (!form.currentState!.validate()) return;
      form.currentState!.save();
      if (widget.confirmation != null && !await confirm(widget.confirmation!)) {
        return;
      }
      if (widget.path == 'products') values['is_active'] = active;
    }
    if (!mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final id = widget.item?['id'];
      if (id == null &&
          (widget.path == 'capital' || widget.path.endsWith('/payments'))) {
        final payload = jsonEncode(values);
        if (payload != lastPayload) {
          operationKey = const Uuid().v4();
          lastPayload = payload;
        }
      }
      await widget.api.request(
        delete
            ? 'DELETE'
            : id == null
            ? 'POST'
            : 'PATCH',
        id == null
            ? widget.path
            : '${widget.path}/${Uri.encodeComponent(id.toString())}',
        intent: operationKey,
        body: delete ? null : values,
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy && !dirty,
    onPopInvokedWithResult: (didPop, _) async {
      if (!didPop &&
          !busy &&
          await confirm('Buang perubahan yang belum disimpan?') &&
          context.mounted) {
        Navigator.pop(context);
      }
    },
    child: widget.embedded
        ? editor()
        : TeaScaffold(title: title, body: editor()),
  );

  Widget editor() => Form(
    key: form,
    child: TeaFormBody(
      title: switch (widget.path) {
        'members' => 'Identitas anggota',
        'users' => 'Identitas staf',
        'ingredients' => 'Informasi bahan',
        'capital' => 'Rincian setoran',
        'products' => 'Informasi produk',
        _ => "Rincian ${title.split(' ').skip(1).join(' ').toLowerCase()}",
      },
      icon: switch (widget.path) {
        'members' || 'users' => Icons.person_outline,
        'capital' => Icons.savings_outlined,
        _ => Icons.edit_note,
      },
      action: TeaFormAction(
        busy ? 'Memproses...' : 'Simpan',
        busy ? null : save,
      ),
      children: [
        for (final f in widget.fields)
          TeaFormField(
            f.label,
            f.options != null
                ? DropdownButtonFormField<String>(
                    initialValue: f.options!.containsKey(widget.item?[f.key])
                        ? widget.item![f.key].toString()
                        : null,
                    decoration: InputDecoration(
                      helperText: f.options!.isEmpty
                          ? 'Belum dikonfigurasi'
                          : null,
                    ),
                    isExpanded: true,
                    items: [
                      for (final e in f.options!.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    validator: (v) => f.validate(v ?? ''),
                    onSaved: (v) => values[f.key] = v,
                    onChanged: busy
                        ? null
                        : (_) => setState(() => dirty = true),
                  )
                : TextFormField(
                    enabled: !busy,
                    initialValue: widget.item?[f.key]?.toString(),
                    keyboardType: f.number
                        ? TextInputType.number
                        : TextInputType.text,
                    validator: (v) => f.validate(v ?? ''),
                    onChanged: (_) {
                      if (!dirty) setState(() => dirty = true);
                    },
                    onSaved: (v) {
                      final raw = (v ?? '').trim();
                      values[f.key] = raw.isEmpty
                          ? null
                          : f.number
                          ? int.parse(raw)
                          : f.decimal
                          ? num.parse(raw.replaceAll(',', '.'))
                          : raw;
                    },
                  ),
          ),
        if (widget.path == 'products')
          SwitchListTile(
            title: const Text('Produk aktif'),
            value: active,
            onChanged: busy
                ? null
                : (v) => setState(() {
                    active = v;
                    dirty = true;
                  }),
          ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              error!,
              style: const TextStyle(fontSize: 12, color: Tea.red),
            ),
          ),
        if (widget.item != null) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: busy ? null : () => save(delete: true),
            style: OutlinedButton.styleFrom(foregroundColor: Tea.red),
            child: const Text('Hapus'),
          ),
        ],
      ],
    ),
  );
}

const productFields = [
  InputSpec('name', 'Nama produk'),
  InputSpec('selling_price', 'Harga jual (Rp)', number: true, positive: true),
  InputSpec(
    'size_ml',
    'Volume (ml)',
    number: true,
    positive: true,
    optional: true,
  ),
  InputSpec('sku', 'SKU', optional: true),
];
