import 'ui/tea_form.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'backend_api.dart';
import 'costing.dart';
import 'data_view.dart';
import 'operations.dart';
import 'records.dart';
import 'staff.dart';
import 'ui/tea_design.dart';

class MorePage extends StatelessWidget {
  const MorePage({
    super.key,
    required this.api,
    required this.staff,
    required this.history,
    required this.logout,
  });
  final BusinessApi api;
  final Staff staff;
  final Widget history;
  final Widget logout;

  void open(BuildContext context, String title, WidgetBuilder builder) {
    openTeaBuilder(context, title, builder);
  }

  void push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final operations = operationPages(api, staff.data, staff.can);
    return Scaffold(
      appBar: AppBar(title: const Text('Lainnya')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            TeaCard(
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProfilePage(staff: staff, logout: logout),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: Tea.sand,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Tea.brown,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          staff.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          roleLabel(staff.role),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Tea.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 20, color: Tea.muted),
                ],
              ),
            ),
            const SectionHeader('Akun'),
            TeaMenuGroup(
              children: [
                TeaMenuRow(
                  icon: Icons.person_outline,
                  title: 'Profil Saya',
                  subtitle: 'Nama, peran dan sesi akun',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProfilePage(staff: staff, logout: logout),
                    ),
                  ),
                ),
                if (staff.role == 'owner' && staff.can('settings.read'))
                  TeaMenuRow(
                    icon: Icons.storefront_outlined,
                    title: 'Pengaturan Usaha',
                    subtitle: 'Nama usaha, zona waktu dan diskon KTM',
                    onTap: () => push(
                      context,
                      SettingsPage(
                        api: api,
                        writable: staff.can('settings.write'),
                      ),
                    ),
                  ),
                if (staff.role == 'owner')
                  TeaMenuRow(
                    icon: Icons.manage_accounts_outlined,
                    title: 'Manajemen Pengguna',
                    subtitle: 'Peran dan akses staf',
                    onTap: () =>
                        push(context, UsersPage(staff: staff, api: api)),
                  ),
                if (staff.can('reports.sales') || staff.can('products.read'))
                  TeaMenuRow(
                    icon: Icons.file_download_outlined,
                    title: 'Ekspor Data',
                    subtitle: 'Salin laporan ke CSV atau JSON',
                    onTap: () =>
                        push(context, ExportPage(api: api, staff: staff)),
                  ),
              ],
            ),
            const SectionHeader('Operasional'),
            TeaMenuGroup(
              children: [
                if (staff.role == 'owner' && staff.can('sales.read'))
                  TeaMenuRow(
                    icon: Icons.receipt_long_outlined,
                    title: 'Riwayat Transaksi',
                    subtitle: 'Nota dan pembatalan penjualan',
                    onTap: () => open(context, 'Riwayat', (_) => history),
                  ),
                if (staff.can('ingredients.read'))
                  TeaMenuRow(
                    icon: Icons.grain_outlined,
                    title: 'Bahan Baku',
                    subtitle: 'Harga beli, satuan dan isi kemasan',
                    onTap: () => open(
                      context,
                      'Bahan Baku',
                      (_) => Records(
                        api,
                        'ingredients',
                        api is TeaTimeApi
                            ? backendIngredientFields
                            : ingredientFields,
                        write:
                            staff.role == 'owner' &&
                            staff.can('ingredients.write'),
                      ),
                    ),
                  ),
                if (staff.can('products.read') && staff.can('recipes.read'))
                  TeaMenuRow(
                    icon: Icons.calculate_outlined,
                    title: 'Hitung HPP',
                    subtitle: 'Biaya bahan dan HPP per botol',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => HppCalculator(api: api),
                      ),
                    ),
                  ),
                if (staff.role == 'owner' && staff.can('recipes.read'))
                  TeaMenuRow(
                    icon: Icons.price_change_outlined,
                    title: 'Simulasi Harga',
                    subtitle: 'Margin, diskon dan komisi',
                    onTap: () =>
                        open(context, 'Simulasi Harga', (_) => const Pricing()),
                  ),
                for (final entry in operations.entries)
                  TeaMenuRow(
                    icon: operationIcon(entry.key),
                    title: entry.key,
                    onTap: () => open(context, entry.key, entry.value),
                  ),
              ],
            ),
            const SectionHeader('Bantuan'),
            TeaMenuGroup(
              children: [
                TeaMenuRow(
                  icon: Icons.help_outline,
                  title: 'Bantuan & FAQ',
                  subtitle: 'Panduan kasir dan pertanyaan umum',
                  onTap: () => push(context, const HelpPage()),
                ),
                TeaMenuRow(
                  icon: Icons.info_outline,
                  title: 'Tentang Aplikasi',
                  subtitle: 'Versi dan informasi Tea Time POS',
                  onTap: () => push(context, const AboutPage()),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Center(child: logout),
          ],
        ),
      ),
    );
  }
}

String roleLabel(String role) => switch (role) {
  'owner' => 'Owner',
  'cashier' || 'kasir' => 'Kasir',
  'finance' => 'Finance',
  _ => role.isEmpty ? 'Pengguna' : role,
};

IconData operationIcon(String title) {
  final lower = title.toLowerCase();
  if (lower.contains('persediaan')) return Icons.inventory_2_outlined;
  if (lower.contains('mutasi')) return Icons.swap_horiz;
  if (lower.contains('pembelian')) return Icons.local_shipping_outlined;
  if (lower.contains('produksi')) return Icons.precision_manufacturing_outlined;
  if (lower.contains('modal')) return Icons.savings_outlined;
  if (lower.contains('anggota')) return Icons.groups_outlined;
  if (lower.contains('kas')) return Icons.account_balance_wallet_outlined;
  return Icons.apps_outlined;
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.staff, this.logout});
  final Staff staff;
  final Widget? logout;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profil Saya')),
    bottomNavigationBar: TeaFormAction(
      'Ubah Profil',
      () => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Ubah Profil'),
          content: const Text(
            'Perubahan nama, email dan peran akun dilakukan oleh owner melalui dashboard pengelola. Aplikasi mobile menampilkan profil yang diberikan server.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
      icon: Icons.person_outline,
    ),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
        children: [
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: Tea.sand,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline,
                size: 44,
                color: Tea.brown,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            staff.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Center(child: TeaPill(roleLabel(staff.role), tone: TeaTone.dark)),
          if (staff.data['email'] != null) ...[
            const SizedBox(height: 6),
            Text(
              '${staff.data['email']}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: Tea.muted),
            ),
          ],
          const SizedBox(height: 20),
          TeaCard(
            child: Column(
              children: [
                ValueLine('Nama', staff.name),
                ValueLine('Peran', roleLabel(staff.role)),
                ValueLine(
                  'ID pengguna',
                  '${staff.data['id'] ?? 'Belum tersedia'}',
                ),
                ValueLine(
                  'Jumlah izin',
                  staff.data['permissions'] is List
                      ? '${(staff.data['permissions'] as List).length} izin'
                      : 'Belum tersedia',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (logout != null) ...[
            const SizedBox(height: 10),
            Center(child: logout!),
          ],
        ],
      ),
    ),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.api, this.writable = false});
  final BusinessApi api;
  final bool writable;

  Future<void> edit(BuildContext context, Json settings) async {
    String name = settings['brand_name'] ?? '';
    String address = settings['brand_address'] ?? '';
    int? discount = settings['ktm_discount_per_unit'];
    final update = await Navigator.of(context).push<Json>(
      MaterialPageRoute(
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, update) => TeaScaffold(
            title: 'Ubah pengaturan usaha',
            body: TeaFormBody(
              title: 'Identitas dan diskon',
              icon: Icons.storefront_outlined,
              action: TeaFormAction(
                'Simpan',
                name.isEmpty || (discount ?? -1) < 0
                    ? null
                    : () => Navigator.pop(ctx, {
                        'brand_name': name,
                        'brand_address': address,
                        'ktm_discount_per_unit': discount,
                        'expected_revision': settings['revision'],
                      }),
              ),
              children: [
                TeaFormField(
                  'Nama usaha',
                  TextFormField(
                    initialValue: name,
                    maxLength: 120,
                    onChanged: (v) => update(() => name = v.trim()),
                  ),
                ),
                TeaFormField(
                  'Alamat',
                  TextFormField(
                    initialValue: address,
                    maxLength: 300,
                    onChanged: (v) => address = v.trim(),
                  ),
                ),
                TeaFormField(
                  'Diskon KTM per botol (Rp)',
                  TextFormField(
                    initialValue: discount?.toString(),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => update(() => discount = int.tryParse(v)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (update == null || !context.mounted) return;
    try {
      await api.request('PATCH', 'settings', body: update);
      api
          .accessDenied
          .value++; // Reload checkout policy and the authenticated workspace.
    } on ApiError catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pengaturan Usaha')),
    body: DataView(
      api: api,
      load: () => api.request('GET', 'settings'),
      builder: (data, refresh) {
        final settings = data is Json ? data : <String, dynamic>{};
        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: Tea.brown,
                onRefresh: () async => refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    TeaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          field(
                            'Nama Usaha',
                            '${settings['business_name'] ?? 'Belum dikonfigurasi'}',
                          ),
                          const Divider(),
                          field(
                            'Alamat',
                            '${settings['address'] ?? 'Belum dikonfigurasi'}',
                          ),
                          const Divider(),
                          field(
                            'Zona Waktu',
                            '${settings['timezone'] ?? 'Belum dikonfigurasi'}',
                          ),
                          const Divider(),
                          field(
                            'Diskon KTM per Botol',
                            settings['ktm_discount_per_unit'] is num
                                ? rupiah(settings['ktm_discount_per_unit'])
                                : 'Belum dikonfigurasi',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (!(writable && settings['revision'] is int))
                      const Text(
                        'Pengaturan bisnis dikelola melalui dashboard pengelola. Data di sini mengikuti konfigurasi server.',
                        style: TextStyle(fontSize: 11.5, color: Tea.muted),
                      ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
            if (writable && settings['revision'] is int)
              TeaFormAction(
                'Ubah pengaturan',
                () => edit(context, settings),
                icon: Icons.edit_outlined,
              ),
          ],
        );
      },
    ),
  );
}

Widget field(String label, String value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 9),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Tea.muted)),
      const SizedBox(height: 3),
      Text(
        value,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
    ],
  ),
);

class UsersPage extends StatefulWidget {
  const UsersPage({super.key, required this.staff, this.api});
  final BusinessApi? api;
  final Staff staff;
  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  Staff get staff => widget.staff;
  BusinessApi? get api => widget.api;
  final query = TextEditingController();
  String search = '';
  int version = 0;
  bool _empty = false;
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  void _syncEmpty(bool empty) {
    if (_empty == empty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _empty = empty);
    });
  }

  void add() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecordEditor(
          api!,
          'users',
          const [
            InputSpec('name', 'Nama staf'),
            InputSpec('email', 'Email akun Supabase terverifikasi'),
            InputSpec(
              'role',
              'Peran',
              options: {'CASHIER': 'Kasir', 'FINANCE': 'Finance'},
            ),
          ],
          null,
          confirmation: 'Hubungkan akun ini dengan peran yang dipilih?',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Manajemen Pengguna')),
    floatingActionButton: api != null && staff.can('users.write') && !_empty
        ? TeaListFab('Tambah Pengguna', add)
        : null,
    body: SafeArea(
      top: false,
      child: RefreshIndicator(
        color: Tea.brown,
        onRefresh: () async => setState(() => version++),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            const SectionHeader('Akun Saat Ini'),
            TeaMenuGroup(
              children: [
                TeaMenuRow(
                  icon: Icons.account_circle_outlined,
                  title: staff.name,
                  subtitle:
                      staff.data['email']?.toString() ?? roleLabel(staff.role),
                  badge: TeaPill(roleLabel(staff.role), tone: TeaTone.dark),
                  trailing: const SizedBox.shrink(),
                ),
              ],
            ),
            if (api != null && staff.can('users.read')) ...[
              const SectionHeader('Staf Terdaftar'),
              TeaSearchField(
                controller: query,
                hint: 'Cari nama atau email staf...',
                onChanged: (value) =>
                    setState(() => search = value.trim().toLowerCase()),
              ),
              const SizedBox(height: 8),
              DataView(
                key: ValueKey(version),
                api: api,
                load: () async {
                  final staffList = <Json>[];
                  for (int page = 1; ; page++) {
                    final rows = await api!.request(
                      'GET',
                      'users',
                      query: {'page': '$page', 'limit': '100'},
                    ) as List;
                    staffList.addAll(rows.whereType<Json>());
                    if (rows.length < 100) return staffList;
                  }
                },
                builder: (data, _) {
                  final rows = (data as List<Json>)
                      .where(
                        (row) => "${row['name']} ${row['email']}"
                            .toLowerCase()
                            .contains(search),
                      )
                      .toList();
                  _syncEmpty(rows.isEmpty);
                  if (rows.isEmpty) {
                    return TeaEmpty(
                      icon: Icons.groups_outlined,
                      title: search.isEmpty
                          ? 'Belum ada staf terdaftar'
                          : 'Tidak ada staf yang cocok',
                      message: search.isEmpty
                          ? 'Akun staf yang sudah dihubungkan akan tampil di sini.'
                          : 'Coba nama atau email lain.',
                      action: search.isNotEmpty
                          ? FilledButton.icon(
                              onPressed: () {
                                query.clear();
                                setState(() => search = '');
                              },
                              icon: const Icon(Icons.filter_alt_off_outlined),
                              label: const Text('Reset pencarian'),
                            )
                          : staff.can('users.write')
                          ? FilledButton.icon(
                              onPressed: add,
                              icon: const Icon(Icons.add),
                              label: const Text('Tambah Pengguna'),
                            )
                          : null,
                    );
                  }
                  return TeaMenuGroup(
                    children: [
                      for (final row in rows)
                        TeaMenuRow(
                          icon: Icons.person_outline,
                          title: row['name'],
                          subtitle:
                              "${row['email'] ?? ''} / ${roleLabel(row['role'].toString().toLowerCase())}",
                          badge: TeaPill(
                            row['active'] == true ? 'Aktif' : 'Nonaktif',
                          ),
                          trailing: const SizedBox.shrink(),
                        ),
                    ],
                  );
                },
              ),
            ],
            const SectionHeader('Peran yang Didukung'),
            TeaMenuGroup(
              children: const [
                TeaMenuRow(
                  icon: Icons.storefront_outlined,
                  title: 'Owner',
                  subtitle:
                      'Akses penuh laporan, produk, operasional dan pengaturan',
                  badge: TeaPill('Owner'),
                  trailing: SizedBox.shrink(),
                ),
                TeaMenuRow(
                  icon: Icons.point_of_sale_outlined,
                  title: 'Kasir',
                  subtitle: 'Katalog, keranjang, pembayaran dan riwayat',
                  badge: TeaPill('Kasir'),
                  trailing: SizedBox.shrink(),
                ),
                TeaMenuRow(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Finance',
                  subtitle: 'Laporan, pengeluaran dan buku kas',
                  badge: TeaPill('Finance'),
                  trailing: SizedBox.shrink(),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    ),
  );
}

class ExportPage extends StatefulWidget {
  const ExportPage({super.key, required this.api, required this.staff});
  final BusinessApi api;
  final Staff staff;
  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  late String type = widget.staff.can('sales.read')
      ? 'Riwayat Penjualan'
      : widget.staff.can('products.read')
      ? 'Produk'
      : 'Laporan Penjualan';
  String format = 'CSV (kompatibel Excel)';
  DateTimeRange period = periodeBulanIni();
  bool busy = false;

  Future<void> choosePeriod() async {
    final next = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: period,
    );
    if (next != null && mounted) setState(() => period = next);
  }

  Future<void> export() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (type == 'Laporan Penjualan' && format.startsWith('CSV')) {
        final report = await widget.api.request(
          'GET',
          'reports/export',
          query: {
            'report': 'sales',
            'format': 'csv',
            'from': tanggalApi(period.start),
            'to': tanggalApi(period.end),
          },
        );
        if (report is! String) throw const ApiError(0, 'INVALID_EXPORT');
        await Clipboard.setData(ClipboardData(text: report));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan CSV disalin ke clipboard.')),
          );
        }
        return;
      }
      if (type == 'Laporan Penjualan') {
        final report = await widget.api.request(
          'GET',
          'reports/sales',
          query: {
            'from': tanggalApi(period.start),
            'to': tanggalApi(period.end),
          },
        );
        await Clipboard.setData(
          ClipboardData(
            text: const JsonEncoder.withIndent('  ').convert(report),
          ),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan JSON disalin ke clipboard.')),
          );
        }
        return;
      }
      final path = switch (type) {
        'Produk' => 'products',
        'Pengeluaran' => 'expenses',
        _ => 'sales',
      };
      final list = <Json>[];
      for (int page = 1; ; page++) {
        final rows = await widget.api.request(
          'GET',
          path,
          query: {
            'page': '$page',
            'limit': '100',
            if (type != 'Produk') 'from': tanggalApi(period.start),
            if (type != 'Produk') 'to': tanggalApi(period.end),
          },
        );
        if (rows is! List) throw const ApiError(0, 'INVALID_EXPORT');
        list.addAll(rows.whereType<Json>());
        if (rows.length < 100) break;
      }
      if (list.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak ada data untuk diekspor.')),
          );
        }
        return;
      }
      final text = format.startsWith('JSON')
          ? JsonEncoder.withIndent('  ').convert(list)
          : csv(list);
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Data disalin ke clipboard. Tempel ke Excel atau aplikasi lain.',
            ),
          ),
        );
      }
    } on ApiError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String csv(List<Json> rows) {
    final headers = <String>{};
    for (final row in rows) {
      headers.addAll(row.keys);
    }
    String cell(dynamic value) {
      final text = '$value'.replaceAll('"', '""');
      return '"$text"';
    }

    return [
      headers.map(cell).join(','),
      for (final row in rows)
        headers.map((key) => cell(row[key] ?? '')).join(','),
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ekspor Data')),
    body: TeaFormBody(
      title: 'Pilihan ekspor',
      icon: Icons.file_download_outlined,
      action: TeaFormAction(
        busy ? 'Menyiapkan...' : 'Ekspor',
        busy ? null : export,
        icon: Icons.content_copy,
      ),
      children: [
        TeaFormField(
          'Jenis data',
          DropdownButtonFormField<String>(
            initialValue: type,
            isExpanded: true,

            items: [
              if (widget.api is TeaTimeApi && widget.staff.can('reports.sales'))
                const DropdownMenuItem(
                  value: 'Laporan Penjualan',
                  child: Text('Laporan Penjualan'),
                ),
              if (widget.staff.can('sales.read'))
                const DropdownMenuItem(
                  value: 'Riwayat Penjualan',
                  child: Text('Riwayat Penjualan'),
                ),
              if (widget.staff.can('products.read'))
                const DropdownMenuItem(value: 'Produk', child: Text('Produk')),
              if (widget.staff.can('expenses.read'))
                const DropdownMenuItem(
                  value: 'Pengeluaran',
                  child: Text('Pengeluaran'),
                ),
            ],
            onChanged: (v) => setState(() => type = v ?? type),
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: choosePeriod,
          borderRadius: Tea.radiusSmall,
          child: TeaFormField(
            'Periode',
            InputDecorator(
              decoration: const InputDecoration(),

              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${periodeRingkas(period.start)} – ${periodeRingkas(period.end)}',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                  const Icon(Icons.date_range, size: 18, color: Tea.muted),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TeaFormField(
          'Format',
          DropdownButtonFormField<String>(
            initialValue: format,
            isExpanded: true,

            items: const [
              DropdownMenuItem(
                value: 'CSV (kompatibel Excel)',
                child: Text('CSV (kompatibel Excel)'),
              ),
              DropdownMenuItem(value: 'JSON', child: Text('JSON')),
            ],
            onChanged: (v) => setState(() => format = v ?? format),
          ),
        ),
        const Text(
          'Data disalin ke clipboard agar dapat ditempel ke Excel atau aplikasi lain. Tidak ada kredensial yang diekspor.',
          style: TextStyle(fontSize: 11, color: Tea.muted),
        ),
      ],
    ),
  );
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bantuan & FAQ')),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          for (final item in const [
            (
              'Bagaimana alur transaksi kasir?',
              'Pilih produk di tab Kasir, periksa jumlah di Keranjang, lalu lanjutkan ke Checkout. Pilih metode pembayaran dan konfirmasi. Jika koneksi terputus, gunakan Periksa pembayaran tertunda untuk mengulang transaksi yang sama.',
            ),
            (
              'Mengapa transaksi menunggu konfirmasi?',
              'Server mungkin belum merespons saat jaringan terputus. Aplikasi menyimpan idempotency key agar transaksi yang sama tidak tercatat dua kali. Buka kembali pembayaran tertunda dan kirim ulang.',
            ),
            (
              'Bagaimana diskon KTM diterapkan?',
              'Aktifkan Pelanggan KTM di halaman Keranjang atau Checkout. Diskon dihitung per botol sesuai kebijakan yang diberikan server.',
            ),
            (
              'Siapa yang dapat membatalkan transaksi?',
              'Hanya owner dengan izin sales.void. Pembatalan memerlukan alasan dan diproses oleh server.',
            ),
            (
              'Mengapa sebagian menu tidak muncul?',
              'Menu mengikuti fitur yang aktif dan izin pada profil akun. Perubahan izin akan memeriksa ulang akses secara otomatis.',
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TeaCard(
                padding: EdgeInsets.zero,
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                    childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    title: Text(
                      item.$1,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          item.$2,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: Tea.brownSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          const TeaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hubungi Pengelola',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'Untuk masalah akun, akses, atau data yang tidak sesuai, hubungi pengelola usaha melalui kanal internal Tea Time.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Tea.brownSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tentang Aplikasi')),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
        children: [
          const Center(
            child: Icon(Icons.eco_rounded, size: 30, color: Color(0xffc9a75d)),
          ),
          const SizedBox(height: 8),
          const Center(child: Wordmark(size: 38)),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'Versi 1.0.0',
              style: TextStyle(fontSize: 11.5, color: Tea.muted),
            ),
          ),
          const SizedBox(height: 24),
          const TeaCard(
            child: Text(
              'Aplikasi kasir internal Tea Time untuk mencatat penjualan, stok, produksi, HPP dan keuangan. Data mengikuti izin serta konfigurasi server.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.6,
                color: Tea.brownSoft,
              ),
            ),
          ),
          const SectionHeader('Informasi'),
          TeaCard(
            child: Column(
              children: [
                ValueLine('Platform', 'Android · Flutter'),
                ValueLine('Mode data', 'REST API & Supabase Auth'),
                ValueLine('Penyimpanan lokal', 'Penyimpanan aman perangkat'),
                ValueLine('Zona bisnis', 'Asia/Jakarta'),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
