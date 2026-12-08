import 'dart:async';
import 'list_filters.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';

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
  final Map<String,String>? options;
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
  });
  final BusinessApi api;
  final String path;
  final List<InputSpec> fields;
  final bool write;
  final bool Function(Json)? editable;
  final Widget Function(Json)? detail;
  @override
  State<Records> createState() => _RecordsState();
}

class _RecordsState extends State<Records> {
  Map<String,String> filters = {};
  String q = '';
  Timer? timer;
  int version = 0, page = 1;
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> edit([Json? item]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            RecordEditor(widget.api, widget.path, widget.fields, item),
      ),
    );
    if (mounted && changed == true) setState(() => version++);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: const InputDecoration(
            labelText: 'Cari',
            prefixIcon: Icon(Icons.search),
          ),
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
        ),
      ),
      if (const {'sales','expenses','products'}.contains(widget.path))
        TextButton.icon(icon:const Icon(Icons.filter_list),label:Text(filters.isEmpty?'Filter':'Filter (${filters.length})'),
          onPressed:()async{
            final next=await showModalBottomSheet<Map<String,String>>(context:context,isScrollControlled:true,
              builder:(_)=>ListFilters(widget.path,filters));
            if(mounted && next!=null) setState((){filters=next;page=1;version++;});
          }),
      if (widget.write)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Tambah'),
            onPressed: edit,
          ),
        ),
      Expanded(
        child: DataView(
          api: widget.api,
          key: ValueKey((q, version, page)),
          load: () => widget.api.request(
            'GET',
            widget.path,
            query: {'q': q, 'page': '$page', 'limit': '20', ...filters},
          ),
          builder: (data, refresh) {
            if (data is! List) {
              return const Center(child: Text('Format daftar tidak dikenal.'));
            }
            final rows = data.whereType<Json>().toList();
            return Column(
              children: [
                Expanded(
                  child: rows.isEmpty
                      ? Center(
                          child: Text(
                            q.isEmpty ? 'Belum ada data.' : 'Tidak ada hasil.',
                          ),
                        )
                      : ListView.builder(
                          itemCount: rows.length,
                          itemBuilder: (context, i) {
                            final row = rows[i];
                            return ListTile(
                              title: Text(
                                '${row[widget.fields.first.key] ?? 'Tanpa nama'}',
                              ),
                              subtitle: Text(
                                widget.fields
                                    .skip(1)
                                    .where((f) => row[f.key] != null)
                                    .map((f) => '${f.label}: ${row[f.key]}')
                                    .join(' · '),
                              ),
                              trailing:
                                  widget.write &&
                                      (widget.editable?.call(row) ?? true)
                                  ? IconButton(
                                      tooltip: 'Ubah',
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => edit(row),
                                    )
                                  : null,
                              onTap: widget.detail == null
                                  ? null
                                  : () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => widget.detail!(row),
                                      ),
                                    ),
                            );
                          },
                        ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Sebelumnya',
                      onPressed: page > 1 ? () => setState(() => page--) : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text('Halaman $page'),
                    IconButton(
                      tooltip: 'Berikutnya',
                      onPressed: rows.length == 20
                          ? () => setState(() => page++)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                    IconButton(
                      tooltip: 'Muat ulang',
                      onPressed: refresh,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    ],
  );
}

class RecordEditor extends StatefulWidget {
  const RecordEditor(this.api, this.path, this.fields, this.item, {super.key,this.confirmation});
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
  bool busy = false, dirty = false;
  late bool active = widget.item?['is_active'] != false;
  String? error;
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
      if(widget.confirmation!=null && !await confirm(widget.confirmation!)) return;
      if (widget.path == 'products') values['is_active'] = active;
    }
    if (!mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final id = widget.item?['id'];
      await widget.api.request(
        delete
            ? 'DELETE'
            : id == null
            ? 'POST'
            : 'PATCH',
        id == null
            ? widget.path
            : '${widget.path}/${Uri.encodeComponent(id.toString())}',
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
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Tambah data' : 'Ubah data'),
      ),
      body: SafeArea(
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final f in widget.fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: f.options!=null ? DropdownButtonFormField<String>(
                    initialValue:f.options!.containsKey(widget.item?[f.key]) ? widget.item![f.key].toString() : null,
                    decoration:InputDecoration(labelText:f.label,helperText:f.options!.isEmpty?'Belum dikonfigurasi':null),
                    isExpanded:true,items:[for(final e in f.options!.entries) DropdownMenuItem(value:e.key,child:Text(e.value))],
                    validator:(v)=>f.validate(v??''),onSaved:(v)=>values[f.key]=v,
                    onChanged:busy?null:(_)=>setState(()=>dirty=true),
                  ) : TextFormField(
                    enabled: !busy,
                    initialValue: widget.item?[f.key]?.toString(),
                    decoration: InputDecoration(labelText: f.label),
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
              if (error != null) Text(error!),
              FilledButton(
                onPressed: busy ? null : save,
                child: Text(busy ? 'Memproses…' : 'Simpan'),
              ),
              if (widget.item != null)
                TextButton(
                  onPressed: busy ? null : () => save(delete: true),
                  child: const Text('Hapus'),
                ),
            ],
          ),
        ),
      ),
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
