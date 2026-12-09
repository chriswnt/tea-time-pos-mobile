import 'api.dart';

class Staff {
  Staff(this.data);
  final Json data;
  String get role => '${data['role']}'.toLowerCase();
  String get name => '${data['name'] ?? 'Pengguna'}';
  bool can(String permission) =>
      data['permissions'] is List &&
      (data['permissions'] as List).contains(permission);
  bool get finance => role == 'owner' || role == 'finance';
  bool get cashier => role == 'cashier' || role == 'kasir' || role == 'owner';
  List get features => data['features'] is List ? data['features'] as List : const [];
}
