import 'operations.dart';
import 'product_detail.dart';
import 'costing.dart';
import 'finance.dart';
import 'sales.dart';
import 'pos.dart';

import 'package:provider/provider.dart';

import 'records.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'data_view.dart';

class Staff {
  Staff(this.data);
  final Json data;
  String get role => '${data['role']}'.toLowerCase();
  bool can(String permission) =>
      data['permissions'] is List &&
      (data['permissions'] as List).contains(permission);
  bool get finance => role == 'owner' || role == 'finance';
  bool get cashier => role == 'cashier' || role == 'kasir' || role == 'owner';
}

class Workspace extends StatefulWidget {
  const Workspace(this.api, this.staff, this.logout, {super.key});
  final BusinessApi api;
  final Staff staff;
  final Widget logout;
  @override
  State<Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<Workspace> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final staff = widget.staff, api = widget.api;
    final history = Records(
      api,
      'sales',
      const [
        InputSpec('invoice', 'Nomor'),
        InputSpec('status', 'Status'),
        InputSpec('payment_method', 'Pembayaran'),
      ],
      write: false,
      detail: (row) => SaleDetail(
        api,
        row['id'].toString(),
        allowVoid: staff.role == 'owner' && staff.can('sales.void'),
      ),
    );
    final pages = <(String, IconData, Widget)>[
      if (staff.finance && staff.can('dashboard.read'))
        ('Beranda', Icons.home_outlined, Overview(api, 'dashboard')),
      if (staff.cashier && staff.can('sales.checkout'))
        (
          'Kasir',
          Icons.point_of_sale,
          ChangeNotifierProvider(
            create: (_) => Cart(),
            child: Catalog(api, staff.data),
          ),
        ),
      if (staff.role == 'owner' && staff.can('products.read'))
        (
          'Produk',
          Icons.inventory_2_outlined,
          Records(
            api,
            'products',
            productFields,
            write: staff.role == 'owner' && staff.can('products.write'),
            detail: (row) => ProductDetail(
              api,
              row['id'].toString(),
              edit: staff.can('products.write'),
              recipes: staff.can('recipes.read'),
              editRecipe: staff.can('recipes.write'),
            ),
          ),
        ),
      if (staff.role != 'owner' && staff.can('sales.read'))
        ('Riwayat', Icons.receipt_long, history),
      if (staff.finance && financePages(api, staff.can, staff.data['features'] is List ? staff.data['features'] : const [],staff.data).isNotEmpty)
        (
          'Keuangan',
          Icons.account_balance_wallet_outlined,
          ModuleMenu(financePages(api, staff.can, staff.data['features'] is List ? staff.data['features'] : const [],staff.data)),
        ),
      (
        staff.role == 'owner' ? 'Lainnya' : 'Profil',
        Icons.person_outline,
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${staff.data['name'] ?? 'Pengguna'}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(staff.role),
            if (staff.role == 'owner' && staff.can('sales.read'))
              ListTile(
                title: const Text('Riwayat'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Riwayat')),
                      body: history,
                    ),
                  ),
                ),
              ),
            ListTile(
              title: const Text('Panduan kasir'),
              onTap: () => showDialog(
                useRootNavigator: false,
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Panduan kasir'),
                  content: const Text(
                    'Pilih produk di Kasir, periksa jumlah di Keranjang, lalu konfirmasi pembayaran. Jika respons terputus, buka Periksa pembayaran tertunda dan ulangi transaksi yang sama.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              ),
            ),
            if (staff.finance && staff.can('ingredients.read'))
              ListTile(
                title: const Text('Bahan baku'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Bahan baku')),
                      body: Records(
                        api,
                        'ingredients',
                        ingredientFields,
                        write:
                            staff.role == 'owner' &&
                            staff.can('ingredients.write'),
                      ),
                    ),
                  ),
                ),
              ),
            if (staff.role == 'owner' && staff.can('recipes.read'))
              ListTile(
                title: const Text('Simulasi harga'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Simulasi harga')),
                      body: const Pricing(),
                    ),
                  ),
                ),
              ),
            if (staff.role == 'owner' && staff.can('settings.read'))
              ListTile(
                title: const Text('Pengaturan bisnis'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SettingsView(api)),
                ),
              ),
            if (staff.finance)
              ...operationPages(api, staff.data, staff.can).entries.map(
                (e) => ListTile(
                  title: Text(e.key),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) => Scaffold(
                        appBar: AppBar(title: Text(e.key)),
                        body: e.value(ctx),
                      ),
                    ),
                  ),
                ),
              ),
            widget.logout,
          ],
        ),
      ),
    ];
    final index = tab.clamp(0, pages.length - 1);
    return Scaffold(
      appBar: AppBar(title: Text(pages[index].$1)),
      body: SafeArea(
        child: IndexedStack(
          index: index,
          children: pages.map((p) => p.$3).toList(),
        ),
      ),
      bottomNavigationBar: pages.length < 2
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (v) => setState(() => tab = v),
              destinations: pages
                  .map(
                    (p) => NavigationDestination(icon: Icon(p.$2), label: p.$1),
                  )
                  .toList(),
            ),
    );
  }
}


