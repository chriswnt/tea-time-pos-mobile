import 'package:uuid/uuid.dart';

import 'api.dart';
import 'staff.dart';

/// Maps the mobile view models to the Express /api/v1 contract.
class TeaTimeApi extends BusinessApi {
  TeaTimeApi(super.config, super.accessToken, {super.refreshSession});

  Map<String, String> queryParams(String path, Map<String, String>? query) {
    final params = Map<String, String>.of(query ?? {});
    if (params['q']?.trim().isEmpty == true) params.remove('q');
    if (path == 'products' && params.containsKey('status')) {
      params['is_active'] = (params.remove('status') == 'active').toString();
    }
    if (path == 'cash/accounts') {
      params.remove('page');
      params.remove('limit');
    }
    return params;
  }

  @override
  Future<(List<Json>, bool)> readPage(
    String path,
    int page,
    int limit,
    Map<String, String> filters,
  ) async {
    int? total;
    final rows = await sendRequest(
      'GET',
      path,
      query: queryParams(path, {
        ...filters,
        'page': '$page',
        'limit': '$limit',
      }),
      onMeta: (meta) => total = int.tryParse('${meta['total']}'),
    );
    if (rows is! List || total == null) {
      throw const FormatException('Invalid list response');
    }
    return (
      [for (final row in rows.whereType<Json>()) decodeRow(path, row)],
      page * limit < total!,
    );
  }

  @override
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) async {
    final params = queryParams(path, query);
    final payload = body == null ? null : encodeBody(path, body);
    final result = await super.request(
      method,
      path,
      query: params.isEmpty ? null : params,
      body: payload,
      intent: intent ?? (method == 'POST' ? const Uuid().v4() : null),
    );
    if (path == 'me') {
      if (result is! Json ||
          result['active'] != true ||
          result['id'] is! String ||
          result['permissions'] is! List ||
          !const {'OWNER', 'CASHIER', 'FINANCE'}.contains(result['role'])) {
        throw const ApiError(403, 'INVALID_PROFILE');
      }
      final profile = {
        ...result,
        'role': result['role'].toString().toLowerCase(),
      };
      final staff = Staff(profile);
      final settings = staff.can('settings.read')
          ? await super.request('GET', 'settings')
          : null;
      return {
        ...profile,
        if (settings is Json) 'checkout': settings,
        'features': [
          if (staff.can('inventory.read')) 'inventory',
          if (staff.can('production.read')) 'production',
          if (staff.can('purchases.read')) 'purchases',
          if (staff.can('capital.read')) 'capital',
          if (staff.can('cash.read')) 'cash_book',
          if (staff.can('reports.sales')) 'financial_reports',
        ],
        if (settings is Json &&
            settings['inventory_mode'] == 'ENABLED' &&
            staff.can('inventory.adjust'))
          'inventory_adjustment_mode': 'physical_count',
        if (staff.can('cash.read'))
          'cash_accounts': await super.request(
            'GET',
            'cash/accounts',
            query: {'is_active': 'true'},
          ),
        if (staff.can('expense-categories.read'))
          'expense_categories': await super.request(
            'GET',
            'expense-categories',
            query: {'is_active': 'true'},
          ),
      };
    }
    if (method == 'GET' &&
        path.endsWith('/recipes') &&
        result is List &&
        result.isNotEmpty) {
      final history = await super.request(
        'GET',
        path.replaceFirst(RegExp(r'/recipes$'), '/cost-history'),
      ) as List;
      final costs = {
        for (final entry in history.whereType<Json>())
          entry['recipe_id']: entry,
      };
      return [
        for (final row in result.whereType<Json>())
          {
            ...decodeRow(path, row),
            'unit_cost': costs[row['id']]?['unit_cost'],
            'effective_date': costs[row['id']]?['effective_at'],
          },
      ];
    }
    if (result is List) {
      return [
        for (final row in result)
          if (row is Json) decodeRow(path, row),
      ];
    }
    return result is Json ? decodeRow(path, result) : result;
  }

  Json encodeBody(String path, Json input) {
    final data = Map<String, dynamic>.of(input);
    final resource = path.split('/').first;
    if ((resource == 'expenses' || path.endsWith('/payments')) &&
        data.containsKey('business_date')) {
      data['date'] = data.remove('business_date');
    }
    if (path == 'capital') {
      final date = data.remove('business_date') as String;
      data['contribution_date'] = date;
      data['allocation_period'] = date.substring(0, 7);
    }
    if (resource == 'purchases' && data.containsKey('items')) {
      data['date'] = data.remove('business_date');
      data['items'] = [
        for (final row in data['items'])
          {
            'ingredient_id': row['ingredient_id'],
            'qty': row['qty'],
            'unit': row['unit'],
            'unit_price': row['unit_price'],
          },
      ];
    }
    if (path == 'production') {
      data['qty_good'] = data.remove('good_qty');
      data['qty_waste'] = data.remove('waste_qty');
      data['produced_at'] = "${data.remove('business_date')}T00:00:00+07:00";
      data['items'] = [
        for (final row in data.remove('inputs'))
          {
            'ingredient_id': row['ingredient_id'],
            'unit': row['unit'],
            'qty_used': row['qty'],
          },
      ];
    }
    if (resource == 'recipes') data.remove('version');
    return data;
  }

  Json decodeRow(String path, Json row) {
    final resource = path.split('/').first;
    if (path.endsWith('/calculate')) {
      return {
        ...row,
        'unit_cost': row['proposed_hpp'],
        'total_cost': num.tryParse('${row['total_cost']}'),
      };
    }
    if (path.endsWith('/recipes') || resource == 'recipes') {
      return {...row, 'yield_qty': num.tryParse('${row['yield_qty']}')};
    }
    if (resource == 'products') {
      final availability = row['availability'];
      return {
        ...row,
        if (availability is Json) ...{
          'track_stock': availability['tracked'],
          'available_stock': availability['qty_on_hand'],
        },
      };
    }
    if (resource == 'sales') {
      return {
        ...row,
        'invoice': row['invoice_no'],
        'net_total': row['total'],
        'time': row['occurred_at'],
      };
    }
    if (path == 'members') {
      return {...row, 'status': row['active'] == true ? 'Aktif' : 'Nonaktif'};
    }
    if (path == 'settings') {
      return {
        ...row,
        'business_name': row['brand_name'],
        'address': row['brand_address'],
      };
    }
    if (path == 'reports/profit-loss') {
      return {...row, 'cost_of_goods_sold': row['cost_of_goods']};
    }
    if (resource == 'expenses') return {...row, 'business_date': row['date']};
    if (path == 'inventory') {
      return {...row, 'item_id': row['id'], 'balance': row['qty_on_hand']};
    }
    if (path == 'inventory/movements') {
      return {
        ...row,
        'delta': row['qty_delta'],
        'source_reference': row['source_id'],
      };
    }
    if (resource == 'production') {
      return {
        ...row,
        'batch_number': row['batch_no'],
        if (row['items'] is List)
          'inputs': [
            for (final item in (row['items'] as List).whereType<Json>())
              {...item, 'qty': item['qty_used']},
          ],
        'good_qty': row['qty_good'],
        'waste_qty': row['qty_waste'],
        'can_post': row['status'] == 'DRAFT',
      };
    }
    if (resource == 'purchases') {
      return {
        ...row,
        'business_date': row['purchase_date'],
        'status': row['receipt_status'],
        if (row['payments'] is List && row['total'] is num)
          'outstanding_amount':
              row['total'] -
              (row['payments'] as List)
                  .whereType<Json>()
                  .where((p) => p['status'] == 'PAID')
                  .fold<num>(0, (sum, p) => sum + p['amount']),
      };
    }
    if (path == 'cash/movements') {
      return {
        ...row,
        'amount': row['amount_signed'],
        'reference': row['source_id'],
      };
    }
    if (path == 'capital') {
      return {...row, 'business_date': row['contribution_date']};
    }
    if (path == 'reports/cash-flow') {
      return {...row, 'cash_in': row['inflow'], 'cash_out': row['outflow']};
    }
    if (path == 'reports/capital') {
      return {
        ...row,
        'contributions': row['total_contributions'],
        'rows': row['by_member'],
      };
    }
    if (path == 'reports/sales' || path == 'dashboard') {
      return {
        ...row,
        'trend': row['series'],
        'payment_methods': row['payment_breakdown'],
        'top_products': row['top_products'] ?? row['products'],
      };
    }
    return row;
  }
}
