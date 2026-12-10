import 'package:flutter/material.dart';

import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/config.dart';
import 'package:teatime_apk_ui/workspace.dart';

class MockApi extends BusinessApi {
  MockApi()
    : super(
        AppConfig(Uri.parse('https://preview.invalid'), Uri(), 'preview'),
        () => null,
      );
  final products = <Json>[
    {
      'id': 'preview-1',
      'name': 'Teh melati contoh',
      'sku': 'DEMO-01',
      'selling_price': 15000,
      'is_active': true,
      'category': 'Minuman',
      'size_ml': 250,
      'track_stock': true,
      'available_stock': 24,
      'active_hpp': 8315,
    },
    {
      'id': 'preview-2',
      'name': 'Teh persik contoh',
      'sku': 'DEMO-02',
      'selling_price': 18000,
      'is_active': true,
      'category': 'Minuman',
      'size_ml': 250,
      'track_stock': true,
      'available_stock': 18,
      'active_hpp': 9120,
    },
  ];
  final ingredients = <Json>[
    {
      'id': 'ing-1',
      'name': 'Teh Herbal',
      'base_unit': 'g',
      'purchase_price': 45000,
      'purchase_quantity': 1000,
    },
    {
      'id': 'ing-2',
      'name': 'Susu UHT',
      'base_unit': 'ml',
      'purchase_price': 22000,
      'purchase_quantity': 1000,
    },
    {
      'id': 'ing-3',
      'name': 'Gula Cair',
      'base_unit': 'ml',
      'purchase_price': 18000,
      'purchase_quantity': 1000,
    },
  ];
  final inventory = <Json>[
    {
      'id': 'inv-1',
      'item_id': 'ing-1',
      'name': 'Teh Herbal',
      'balance': 1.2,
      'unit': 'kg',
      'tracking_status': 'Aktif',
    },
    {
      'id': 'inv-2',
      'item_id': 'ing-2',
      'name': 'Susu UHT',
      'balance': 6,
      'unit': 'liter',
      'tracking_status': 'Aktif',
    },
    {
      'id': 'inv-3',
      'item_id': 'ing-3',
      'name': 'Gula Cair',
      'balance': 4.5,
      'unit': 'liter',
      'tracking_status': 'Aktif',
    },
  ];
  final demoSales = <Json>[
    {
      'id': 'sale-243',
      'invoice': 'TRX-00243',
      'status': 'POSTED',
      'business_date': '2026-12-09',
      'time': '17.32',
      'payment_method': 'CASH',
      'subtotal': 48000,
      'discount_total': 6000,
      'net_total': 42000,
      'items': [
        {
          'product_name': 'Teh melati contoh',
          'qty': 2,
          'unit_price': 15000,
          'line_total': 30000,
        },
        {
          'product_name': 'Teh persik contoh',
          'qty': 1,
          'unit_price': 18000,
          'line_total': 18000,
        },
      ],
    },
    {
      'id': 'sale-242',
      'invoice': 'TRX-00242',
      'status': 'POSTED',
      'business_date': '2026-12-09',
      'time': '16.20',
      'payment_method': 'QRIS',
      'subtotal': 15000,
      'discount_total': 0,
      'net_total': 15000,
      'items': [
        {
          'product_name': 'Teh melati contoh',
          'qty': 1,
          'unit_price': 15000,
          'line_total': 15000,
        },
      ],
    },
    {
      'id': 'sale-241',
      'invoice': 'TRX-00241',
      'status': 'POSTED',
      'business_date': '2026-12-09',
      'time': '15.48',
      'payment_method': 'CASH',
      'subtotal': 15000,
      'discount_total': 0,
      'net_total': 15000,
      'items': [
        {
          'product_name': 'Teh persik contoh',
          'qty': 1,
          'unit_price': 18000,
          'line_total': 18000,
        },
      ],
    },
  ];
  final purchases = <Json>[
    {
      'id': 'po-12',
      'supplier': 'CV Sinar Teh',
      'receipt_status': 'RECEIVED',
      'payment_status': 'PAID',
      'status': 'POSTED',
      'business_date': '2026-12-09',
      'total': 750000,
      'outstanding_amount': 0,
      'items': [
        {
          'ingredient_name': 'Teh Herbal',
          'qty': 2000,
          'unit': 'g',
          'line_total': 750000,
        },
      ],
    },
    {
      'id': 'po-11',
      'supplier': 'CV Daun Segar',
      'receipt_status': 'RECEIVED',
      'payment_status': 'PAID',
      'status': 'POSTED',
      'business_date': '2026-12-06',
      'total': 500000,
      'outstanding_amount': 0,
      'items': [
        {
          'ingredient_name': 'Susu UHT',
          'qty': 10000,
          'unit': 'ml',
          'line_total': 500000,
        },
      ],
    },
  ];
  final production = <Json>[
    {
      'id': 'prd-12',
      'batch_number': 'PRD-0012',
      'product_name': 'Teh melati contoh',
      'status': 'POSTED',
      'good_qty': 20,
      'waste_qty': 1,
      'business_date': '2026-12-09',
      'can_post': false,
      'inputs': [
        {'ingredient_name': 'Teh Herbal', 'qty': 200, 'unit': 'g'},
      ],
    },
    {
      'id': 'prd-11',
      'batch_number': 'PRD-0011',
      'product_name': 'Teh persik contoh',
      'status': 'DRAFT',
      'good_qty': 15,
      'waste_qty': 0,
      'business_date': '2026-12-08',
      'can_post': false,
      'inputs': [
        {'ingredient_name': 'Teh Herbal', 'qty': 150, 'unit': 'g'},
      ],
    },
  ];
  final expenses = <Json>[
    {
      'id': 'exp-1',
      'description': 'Sewa Kios',
      'amount': 500000,
      'business_date': '2026-12-05',
      'status': 'POSTED',
      'category_name': 'Operasional',
      'account_name': 'Kas',
      'notes': 'Sewa bulan Desember',
    },
    {
      'id': 'exp-2',
      'description': 'Listrik',
      'amount': 125000,
      'business_date': '2026-12-05',
      'status': 'POSTED',
      'category_name': 'Utilitas',
      'account_name': 'Kas',
    },
  ];
  final members = <Json>[
    {'id': 'member-1', 'name': 'Budi', 'status': 'ACTIVE'},
    {'id': 'member-2', 'name': 'Sari', 'status': 'ACTIVE'},
  ];
  final capital = <Json>[
    {
      'id': 'cap-1',
      'member_name': 'Budi',
      'business_date': '2026-12-02',
      'amount': 2000000,
      'status': 'POSTED',
    },
    {
      'id': 'cap-2',
      'member_name': 'Sari',
      'business_date': '2026-12-03',
      'amount': 500000,
      'status': 'POSTED',
    },
  ];
  final cashMovements = <Json>[
    {
      'id': 'cash-1',
      'description': 'Penjualan harian',
      'account_name': 'Kas',
      'amount': 3870000,
      'business_date': '2026-12-09',
      'reference': 'TRX-00243',
    },
    {
      'id': 'cash-2',
      'description': 'Pembelian bahan',
      'account_name': 'Kas',
      'amount': -750000,
      'business_date': '2026-12-09',
      'reference': 'PO-0012',
    },
    {
      'id': 'cash-3',
      'description': 'Beban listrik',
      'account_name': 'Kas',
      'amount': -500000,
      'business_date': '2026-12-05',
      'reference': 'EXP-002',
    },
  ];
  final recipes = <String, List<Json>>{
    'preview-1': [
      {
        'id': 'recipe-1',
        'version': 1,
        'status': 'APPROVED',
        'unit_cost': 8315,
        'total_cost': 83150,
        'yield_qty': 10,
        'effective_date': '2026-12-01',
        'items': [
          {
            'ingredient_id': 'ing-1',
            'ingredient_name': 'Teh Herbal',
            'qty': 10,
            'unit': 'g',
          },
          {
            'ingredient_id': 'ing-2',
            'ingredient_name': 'Susu UHT',
            'qty': 150,
            'unit': 'ml',
          },
          {
            'ingredient_id': 'ing-3',
            'ingredient_name': 'Gula Cair',
            'qty': 20,
            'unit': 'ml',
          },
        ],
      },
    ],
    'preview-2': [
      {
        'id': 'recipe-2',
        'version': 1,
        'status': 'APPROVED',
        'unit_cost': 9120,
        'total_cost': 91200,
        'yield_qty': 10,
        'effective_date': '2026-12-01',
        'items': [
          {
            'ingredient_id': 'ing-1',
            'ingredient_name': 'Teh Herbal',
            'qty': 12,
            'unit': 'g',
          },
          {
            'ingredient_id': 'ing-2',
            'ingredient_name': 'Susu UHT',
            'qty': 160,
            'unit': 'ml',
          },
          {
            'ingredient_id': 'ing-3',
            'ingredient_name': 'Gula Cair',
            'qty': 24,
            'unit': 'ml',
          },
        ],
      },
    ],
  };
  int serial = 2;
  int saleSerial = 243;

  Json get summary => {
    'net_sales': 3870000,
    'gross_profit': 2115000,
    'operating_expenses': 1250000,
    'transaction_count': 214,
    'quantity_sold': 232,
  };

  List<Json> get trend {
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    const values = [280000, 420000, 360000, 510000, 470000, 390000, 650000, 430000, 360000];
    final start = DateTime(now.year, now.month, now.day - values.length + 1);
    return [
      for (var i = 0; i < values.length; i++)
        {
          'date': DateTime(start.year, start.month, start.day + i)
              .toIso8601String()
              .substring(0, 10),
          'net_sales': values[i],
        },
    ];
  }

  List<Json> filtered(List<Json> rows, String? q, List<String> keys) {
    final term = q?.trim().toLowerCase() ?? '';
    if (term.isEmpty) return [for (final row in rows) Json.of(row)];
    return [
      for (final row in rows)
        if (keys.any((key) => '${row[key] ?? ''}'.toLowerCase().contains(term)))
          Json.of(row),
    ];
  }

  final Json settings = {
    'business_name': 'Tea Time', 'address': 'Jl. Melati No. 12, Bandung',
    'timezone': 'Asia/Jakarta', 'ktm_discount_per_unit': 6000, 'revision': 1,
    'payment_methods': ['CASH', 'QRIS', 'TRANSFER'],
  };
  int nextId = 1;
  final users = <Json>[
    {'name': 'Owner uji', 'role': 'OWNER', 'active': true, 'email': 'owner@mock.invalid'},
  ];

  Json writeRow(List<Json> rows, String method, String path, Json body) {
    final id = path.split('/').last;
    if (method == 'POST') {
      final row = {...body, 'id': 'local-${nextId++}'};
      rows.insert(0, row);
      changes.value++;
      return Json.of(row);
    }
    final index = rows.indexWhere((row) => row['id'] == id);
    if (index < 0) throw const ApiError(404, 'NOT_FOUND');
    if (method == 'DELETE') {
      final removed = rows.removeAt(index);
      changes.value++;
      return Json.of(removed);
    }
    rows[index].addAll(body);
    changes.value++;
    return Json.of(rows[index]);
  }

  @override
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) async {
    final q = query?['q'];
    final parts = path.split('/');
    if (method == 'GET' && path == 'users') return filtered(users, q, ['name']);
    if (method == 'POST' && path == 'inventory/adjustments' && body != null) {
      final row = inventory.firstWhere((r) => r['item_id'] == body['item_id']);
      row['balance'] = body['physical_quantity'];
      changes.value++;
      return Json.of(row);
    }
    if (path.endsWith('/recipes') && method == 'POST' && body != null) {
      final versions = recipes.putIfAbsent(parts[1], () => <Json>[]);
      return writeRow(versions, method, path, {...body, 'status': 'DRAFT', 'version': versions.length + 1});
    }
    if (parts.first == 'recipes' && method == 'PATCH' && body != null) {
      final versions = recipes.values.firstWhere((rows) => rows.any((r) => r['id'] == parts.last));
      return writeRow(versions, method, path, body);
    }
    final collections = {
      'users': users, 'ingredients': ingredients, 'members': members,
      'capital': capital, 'expenses': expenses, 'production': production, 'purchases': purchases,
    };
    final rows = collections[parts.first];
    if (rows != null && parts.length <= 2 && method != 'GET') {
      return writeRow(rows, method, path, {
        if (method == 'POST') 'status': 'DRAFT',
        if (parts.first == 'users') 'active': true,
        if (parts.first == 'purchases' && method == 'POST') ...{
          'receipt_status': 'DRAFT', 'payment_status': 'UNPAID',
        },
        ...?body,
      });
    }
    if (path == 'dashboard') return {'summary': summary};
    if (path == 'reports/sales') {
      return {
        'summary': summary,
        'trend': trend,
        'top_products': [
          {'product_name': 'Teh melati contoh', 'qty': 120, 'net_sales': 1800000},
          {'product_name': 'Teh persik contoh', 'qty': 95, 'net_sales': 1710000},
        ],
        'payment_methods': [
          {'payment_method': 'CASH', 'amount': 2320000},
          {'payment_method': 'QRIS', 'amount': 1550000},
        ],
      };
    }
    if (path == 'reports/cash-flow') {
      return {
        'summary': {
          'opening_balance': 2750000,
          'cash_in': 3870000,
          'cash_out': 1250000,
          'closing_balance': 5370000,
        },
      };
    }
    if (path == 'reports/profit-loss') {
      return {
        'summary': {
          'net_sales': 3870000,
          'cost_of_goods_sold': 1754000,
          'gross_profit': 2116000,
          'operating_expenses': 1250000,
          'net_profit': 866000,
        },
      };
    }
    if (path == 'reports/capital') {
      return {
        'summary': {
          'contributions': 2000000,
          'withdrawals': 1000000,
          'closing_capital': 10000000,
        },
      };
    }
    if (path == 'settings') {
      if (method == 'PATCH' && body != null) {
        settings.addAll({
          'business_name': body['brand_name'], 'address': body['brand_address'],
          'ktm_discount_per_unit': body['ktm_discount_per_unit'],
          'revision': (settings['revision'] as int) + 1,
        });
        changes.value++;
      }
      return {...settings, 'brand_name': settings['business_name'], 'brand_address': settings['address']};
    }
    if (path == 'sales/checkout' && method == 'POST' && body != null) {
      final lines = <Json>[];
      var subtotal = 0;
      for (final item in (body['items'] as List? ?? []).whereType<Json>()) {
        final id = item['product_id'];
        final index = products.indexWhere((p) => p['id'] == id);
        if (index < 0) continue;
        final price = products[index]['selling_price'] is int
            ? products[index]['selling_price'] as int
            : 0;
        final qty = item['qty'] is int ? item['qty'] as int : 1;
        subtotal += price * qty;
        lines.add({
          'product_name': products[index]['name'],
          'qty': qty,
          'unit_price': price,
          'line_total': price * qty,
        });
      }
      final expected = body['expected_total'] is num
          ? (body['expected_total'] as num).toInt()
          : subtotal;
      saleSerial++;
      final now = DateTime.now().toUtc().add(const Duration(hours: 7));
      final sale = <String, dynamic>{
        'id': 'sale-$saleSerial',
        'invoice': 'TRX-00$saleSerial',
        'status': 'POSTED',
        'business_date': now.toIso8601String().substring(0, 10),
        'time': '${now.hour.toString().padLeft(2, '0')}.${now.minute.toString().padLeft(2, '0')}',
        'payment_method': body['payment_method'],
        'subtotal': subtotal,
        'discount_total': subtotal - expected,
        'net_total': expected,
        'items': lines,
      };
      demoSales.insert(0, sale);
      changes.value++;
      return Json.of(sale);
    }
    if (path == 'sales') return filtered(demoSales, q, ['invoice', 'status', 'payment_method']);
    if (path.startsWith('sales/') && method == 'GET') {
      final id = path.split('/').last;
      final index = demoSales.indexWhere((s) => s['id'] == id);
      if (index < 0) throw const ApiError(404, 'NOT_FOUND');
      return Json.of(demoSales[index]);
    }
    if (path == 'ingredients') return filtered(ingredients, q, ['name', 'base_unit']);
    if (path == 'inventory') return filtered(inventory, q, ['name', 'unit']);
    if (path == 'inventory/movements') {
      return [
        {
          'item_name': 'Teh Herbal',
          'type': 'PURCHASE',
          'delta': 2000,
          'unit': 'g',
          'source_reference': 'PO-0012',
        },
        {
          'item_name': 'Teh Herbal',
          'type': 'PRODUCTION',
          'delta': -200,
          'unit': 'g',
          'source_reference': 'PRD-0012',
        },
      ];
    }
    if (path == 'purchases') return filtered(purchases, q, ['supplier', 'receipt_status', 'payment_status']);
    if (path.startsWith('purchases/') && method == 'GET') {
      final id = path.split('/').last;
      final index = purchases.indexWhere((p) => p['id'] == id);
      if (index < 0) throw const ApiError(404, 'NOT_FOUND');
      return Json.of(purchases[index]);
    }
    if (path == 'production') return filtered(production, q, ['batch_number', 'product_name', 'status']);
    if (path.startsWith('production/') && method == 'POST') return {};
    if (path == 'expenses') return filtered(expenses, q, ['description', 'status', 'category_name']);
    if (path.startsWith('expenses/') && method == 'GET') {
      final id = path.split('/').last;
      final index = expenses.indexWhere((e) => e['id'] == id);
      if (index < 0) throw const ApiError(404, 'NOT_FOUND');
      return Json.of(expenses[index]);
    }
    if (path == 'capital') return [for (final row in capital) Json.of(row)];
    if (path == 'members') return [for (final row in members) Json.of(row)];
    if (path == 'cash/accounts') {
      return [
        {'id': 'cash-1', 'name': 'Kas'},
        {'id': 'bank-1', 'name': 'Bank'},
      ];
    }
    if (path == 'cash/movements') {
      return [for (final row in cashMovements) Json.of(row)];
    }
    if (path.endsWith('/recipes') && method == 'GET') {
      final productId = path.split('/')[1];
      return [
        for (final row in recipes[productId] ?? <Json>[]) Json.of(row),
      ];
    }
    if (path.startsWith('recipes/') && path.endsWith('/calculate')) {
      final id = path.split('/')[1];
      Json? recipe;
      for (final row in recipes.values.expand((rows) => rows)) {
        if (row['id'] == id) {
          recipe = row;
          break;
        }
      }
      return {
        'unit_cost': recipe?['unit_cost'] ?? 0,
        'total_cost': recipe?['total_cost'] ?? 0,
        'can_approve': false,
        if (recipe?['version'] != null) 'version': recipe!['version'],
      };
    }
    if (path == 'products' && method == 'GET') {
      final term = q?.toLowerCase() ?? '';
      return products
          .where((p) => '${p['name']} ${p['sku']}'.toLowerCase().contains(term))
          .map((p) => Json.of(p))
          .toList();
    }
    if (path == 'products' && method == 'POST' && body != null) {
      final row = {...body, 'id': 'preview-${++serial}', 'is_active': true};
      products.add(row);
      changes.value++;
      return Json.of(row);
    }
    if (path.startsWith('products/') && !path.endsWith('/recipes')) {
      final id = path.split('/').last;
      final index = products.indexWhere((p) => p['id'] == id);
      if (index < 0) throw const ApiError(404, 'NOT_FOUND');
      if (method == 'GET') return Json.of(products[index]);
      if (method == 'PATCH' && body != null) {
        products[index].addAll(body);
        changes.value++;
        return Json.of(products[index]);
      }
      if (method == 'DELETE') {
        products.removeAt(index);
        changes.value++;
        return null;
      }
    }
    throw const ApiError(403, 'DEVELOPMENT_ONLY');
  }
}

class MockHome extends StatefulWidget {
  const MockHome({super.key, this.onLogout});
  final VoidCallback? onLogout;
  @override
  State<MockHome> createState() => _MockHomeState();
}

class _MockHomeState extends State<MockHome> {
  final api = MockApi();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Material(
        color: Color(0xffeee4cf),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Text(
              'Fixture pengujian · Data sintetis',
              style: TextStyle(fontSize: 11.5, color: Color(0xff503729)),
            ),
          ),
        ),
      ),
      Expanded(
        child: Workspace(
          api,
          Staff({
            'id': 'preview',
            'name': 'Owner uji',
            'role': 'owner',
            'email': 'owner@mock.invalid',
            'features': [
              'inventory',
              'purchases',
              'production',
              'capital',
              'cash_book',
              'financial_reports',
            ],
            'permissions': ['*'],
            'inventory_adjustment_mode': 'physical_count',
            'checkout': api.settings,
            'expense_categories': [
              {'id': 'cat-op', 'name': 'Operasional', 'type': 'OPERATING'},
              {'id': 'cat-util', 'name': 'Utilitas', 'type': 'OPERATING'},
            ],
          }),
          widget.onLogout == null
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: widget.onLogout,
                  child: const Text('Keluar'),
                ),
        ),
      ),
    ],
  );
}
