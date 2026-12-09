import 'api.dart';

class Staff {
  Staff(this.data);
  final Json data;
  String get role => '${data['role']}'.toLowerCase();
  String get name => '${data['name'] ?? 'Pengguna'}';
  bool can(String permission) {
    final grants = data['permissions'];
    if (grants is! List) return false;
    final aliases = switch (permission) {
      'sales.checkout' => ['sales:create'],
      'sales.read' => ['sales:read:own', 'sales:read:all'],
      'dashboard.read' => ['dashboard:read:own', 'dashboard:read:all'],
      'reports.sales' ||
      'reports.profit_loss' ||
      'reports.cash_flow' ||
      'reports.capital' => ['reports:read'],
      'expenses.reverse' => ['expenses:write'],
      'inventory.adjust' => ['inventory:write'],
      'production.post' => ['production:write'],
      _ => [permission.replaceAll('.', ':')],
    };
    return grants.contains('*') ||
        grants.contains(permission) ||
        aliases.any(grants.contains);
  }

  bool get finance => role == 'owner' || role == 'finance';
  bool get cashier => role == 'cashier' || role == 'kasir' || role == 'owner';
  List get features =>
      data['features'] is List ? data['features'] as List : const [];
}
