import 'package:flutter/material.dart';

import 'api.dart';
import 'config.dart';
import 'workspace.dart';

class DevelopmentApi extends BusinessApi {
  DevelopmentApi()
    : super(
        AppConfig(Uri.parse('https://preview.invalid'), Uri(), 'preview'),
        () => null,
      );
  final products = <Json>[
    {
      'id': 'preview-1',
      'name': 'Teh melati contoh',
      'sku': 'DEMO-01',
      'selling_price': 11000,
      'is_active': true,
    },
    {
      'id': 'preview-2',
      'name': 'Teh persik contoh',
      'sku': 'DEMO-02',
      'selling_price': 13000,
      'is_active': true,
    },
  ];
  int serial = 2;
  @override
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) async {
    if (path == 'dashboard' || path == 'reports/sales') {
      return {
        'summary': {'net_sales': 0, 'quantity_sold': 0, 'transaction_count': 0},
      };
    }
    if (path == 'sales') return <Json>[];
    if (path == 'products' && method == 'GET') {
      final q = query?['q']?.toLowerCase() ?? '';
      return products
          .where((p) => '${p['name']} ${p['sku']}'.toLowerCase().contains(q))
          .map((p) => Json.of(p))
          .toList();
    }
    if (path == 'products' && method == 'POST' && body != null) {
      final row = {...body, 'id': 'preview-${++serial}', 'is_active': true};
      products.add(row);
      changes.value++;
      return Json.of(row);
    }
    if (path.startsWith('products/')) {
      final index = products.indexWhere((p) => p['id'] == path.split('/').last);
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

class DevelopmentHome extends StatefulWidget {
  const DevelopmentHome({super.key});
  @override
  State<DevelopmentHome> createState() => _DevelopmentHomeState();
}

class _DevelopmentHomeState extends State<DevelopmentHome> {
  final api = DevelopmentApi();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Material(
        color: Color(0xffede1c8),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: Text('Mode pengembangan · Data contoh lokal'),
          ),
        ),
      ),
      Expanded(
        child: Workspace(
          api,
          Staff({
            'id': 'preview',
            'name': 'Owner demo',
            'role': 'owner',
            'permissions': [
              'dashboard.read',
              'sales.checkout',
              'products.read',
              'products.write',
              'sales.read',
              'reports.sales',
            ],
          }),
          const Text('Pembayaran dinonaktifkan dalam demo.'),
        ),
      ),
    ],
  );
}
