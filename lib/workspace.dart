import 'dashboard.dart';
import 'finance.dart';
import 'more.dart';
import 'operations.dart';
import 'pos.dart';
import 'products.dart';
import 'records.dart';
import 'sales.dart';
import 'staff.dart';
import 'ui/tea_design.dart';

import 'package:provider/provider.dart';

import 'package:flutter/material.dart';

import 'api.dart';
import 'costing.dart';

export 'staff.dart' show Staff;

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
  final Set<int> _visited = {0};
  List<String> _labels = const [];

  void _select(String label) {
    final index = _labels.indexOf(label);
    if (index >= 0) {
      setState(() {
        tab = index;
        _visited.add(index);
      });
    }
  }

  void _pushPage(String title, WidgetBuilder builder) {
    openTeaBuilder(context, title, builder);
  }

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
    final operations = operationPages(api, staff.data, staff.can);
    final financeAvailable = financePages(
      api,
      staff.can,
      staff.features,
      staff.data,
    ).isNotEmpty;
    final quickLinks = <QuickLink>[
      if (operations['Persediaan'] != null)
        QuickLink(
          icon: Icons.inventory_2_outlined,
          label: 'Stok',
          onTap: () => _pushPage('Persediaan', operations['Persediaan']!),
        ),
      if (staff.can('products.read') && staff.can('recipes.read'))
        QuickLink(
          icon: Icons.calculate_outlined,
          label: 'HPP',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => HppCalculator(api: api)),
          ),
        ),
      if (operations['Pembelian'] != null)
        QuickLink(
          icon: Icons.local_shipping_outlined,
          label: 'Pembelian',
          onTap: () => _pushPage('Pembelian', operations['Pembelian']!),
        ),
      if (staff.can('sales.read'))
        QuickLink(
          icon: Icons.receipt_long_outlined,
          label: 'Riwayat',
          onTap: () => _pushPage('Riwayat', (_) => history),
        ),
    ];
    final pages = <(String, IconData, Widget)>[
      if (staff.finance && staff.can('dashboard.read'))
        (
          'Beranda',
          Icons.home_outlined,
          Dashboard(
            api: api,
            staff: staff,
            quickLinks: quickLinks,
            onOpenCashier: staff.cashier && staff.can('sales.checkout')
                ? () => _select('Kasir')
                : null,
          ),
        ),
      if (staff.cashier && staff.can('sales.checkout'))
        (
          'Kasir',
          Icons.point_of_sale_outlined,
          TeaScaffold(
            title: 'Kasir',
            body: ChangeNotifierProvider(
              create: (_) => Cart(),
              child: Catalog(api, staff.data),
            ),
          ),
        ),
      if (staff.role == 'owner' && staff.can('products.read'))
        (
          'Produk',
          Icons.inventory_2_outlined,
          ProductsPage(api: api, staff: staff),
        ),
      if (staff.role != 'owner' && staff.can('sales.read'))
        (
          'Riwayat',
          Icons.receipt_long_outlined,
          TeaScaffold(title: 'Riwayat', body: history),
        ),
      if (staff.finance && financeAvailable)
        (
          'Keuangan',
          Icons.account_balance_wallet_outlined,
          FinanceHome(api: api, staff: staff, operations: operations),
        ),
      (
        staff.role == 'owner' ? 'Lainnya' : 'Profil',
        Icons.person_outline,
        MorePage(
          api: api,
          staff: staff,
          history: history,
          logout: widget.logout,
        ),
      ),
    ];
    _labels = pages.map((page) => page.$1).toList();
    final index = tab.clamp(0, pages.length - 1);
    _visited.add(index);
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          for (var i = 0; i < pages.length; i++)
            if (_visited.contains(i)) pages[i].$3 else const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: pages.length < 2
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (value) => setState(() {
                tab = value;
                _visited.add(value);
              }),
              destinations: pages
                  .map(
                    (page) => NavigationDestination(
                      icon: Icon(page.$2),
                      label: page.$1,
                    ),
                  )
                  .toList(),
            ),
    );
  }
}
