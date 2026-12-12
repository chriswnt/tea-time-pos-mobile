import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/backend_api.dart';
import 'package:teatime_apk_ui/config.dart';
import 'package:teatime_apk_ui/staff.dart';

/// Opt-in verification against the real Express backend and Supabase project.
///
/// Run with credentials in the environment so no secret is committed:
///   $env:TEATIME_OWNER_EMAIL='...'
///   $env:TEATIME_OWNER_PASSWORD='...'
///   flutter test test/live_backend_test.dart
Future<Map<String, dynamic>> _login(
  AppConfig config,
  String email,
  String password,
) async {
  final response = await http.post(
    config.auth.replace(
      path: '/auth/v1/token',
      queryParameters: {'grant_type': 'password'},
    ),
    headers: {'apikey': config.publicKey, 'Content-Type': 'application/json'},
    body: jsonEncode({'email': email, 'password': password}),
  );
  expect(response.statusCode, 200, reason: response.body);
  return jsonDecode(response.body) as Map<String, dynamic>;
}

void main() {
  final env = Platform.environment;
  final email = env['TEATIME_OWNER_EMAIL'];
  final password = env['TEATIME_OWNER_PASSWORD'];
  final cashierEmail = env['TEATIME_CASHIER_EMAIL'];
  final cashierPassword = env['TEATIME_CASHIER_PASSWORD'];
  final financeEmail = env['TEATIME_FINANCE_EMAIL'];
  final financePassword = env['TEATIME_FINANCE_PASSWORD'];
  AppConfig? config;
  try {
    final file = jsonDecode(File('.env.staging.json').readAsStringSync());
    final base = Uri.parse('${env['API_BASE_URL'] ?? file['API_BASE_URL']}');
    config = AppConfig(
      base,
      Uri.parse('${file['SUPABASE_URL']}'),
      '${file['SUPABASE_ANON_KEY']}',
      timeout: const {'localhost', '127.0.0.1', '10.0.2.2'}.contains(base.host)
          ? const Duration(seconds: 20)
          : const Duration(seconds: 90),
    );
  } on Exception {
    config = null;
  }
  final ready = config != null && email != null && password != null;

  group(
    'Backend live',
    () {
      late AppConfig cfg;
      late String token;
      late TeaTimeApi api;

      setUpAll(() async {
        cfg = config!;
        final session = await _login(cfg, email!, password!);
        token = session['access_token'] as String;
        api = TeaTimeApi(cfg, () => token);
      });

      test('Login Supabase asli dan profil owner', () async {
        final profile = await api.request('GET', 'me');
        expect(profile['role'], 'owner');
        expect(profile['active'], isTrue);
        expect(profile['permissions'], contains('*'));
        expect(Staff(profile).can('settings.write'), isTrue);
        expect(profile['checkout'], isA<Map>());
        expect(profile['cash_accounts'], isEmpty);
        expect(profile['expense_categories'], isNotEmpty);
        final users = await api.request('GET', 'users') as List;
        expect(users, hasLength(greaterThanOrEqualTo(3)));
        expect(
          users.map((row) => row['role']),
          containsAll(['OWNER', 'CASHIER', 'FINANCE']),
        );
      });

      test('Login kasir dan finance memakai peran server', () async {
        if (cashierEmail == null ||
            cashierPassword == null ||
            financeEmail == null ||
            financePassword == null) {
          markTestSkipped('Set kredensial kasir dan finance untuk tes peran.');
          return;
        }
        final cashierSession = await _login(cfg, cashierEmail, cashierPassword);
        final cashier = TeaTimeApi(
          cfg,
          () => cashierSession['access_token'] as String,
        );
        final cashierProfile = await cashier.request('GET', 'me');
        expect(cashierProfile['role'], 'cashier');
        expect(Staff(cashierProfile).can('sales.checkout'), isTrue);
        expect(Staff(cashierProfile).can('reports.sales'), isFalse);
        await expectLater(
          cashier.request('GET', 'reports/profit-loss'),
          throwsA(isA<ApiError>().having((e) => e.status, 'status', 403)),
        );

        final financeSession = await _login(cfg, financeEmail, financePassword);
        final finance = TeaTimeApi(
          cfg,
          () => financeSession['access_token'] as String,
        );
        final financeProfile = await finance.request('GET', 'me');
        expect(financeProfile['role'], 'finance');
        expect(Staff(financeProfile).can('expenses.write'), isTrue);
        expect(Staff(financeProfile).can('sales.checkout'), isFalse);
        expect(financeProfile['expense_categories'], isA<List>());
      });

      test('Empty state produk dan laporan tanpa transaksi', () async {
        final products = await api.request('GET', 'products') as List;
        expect(products, isEmpty);
        final dashboard = await api.request('GET', 'dashboard');
        expect(dashboard['summary'], isA<Map>());
        for (final path in [
          'reports/sales',
          'reports/profit-loss',
          'reports/cash-flow',
          'reports/capital',
        ]) {
          expect(await api.request('GET', path), isA<Map>(), reason: path);
        }
      });

      test('CRUD produk memakai backend dan dibersihkan kembali', () async {
        final stamp = DateTime.now().microsecondsSinceEpoch;
        final created = await api.request(
          'POST',
          'products',
          body: {
            'name': 'Uji Integrasi $stamp',
            'sku': 'UJI-$stamp',
            'selling_price': 15000,
            'size_ml': 250,
          },
        );
        final id = created['id'] as String;
        expect(created['selling_price'], 15000);

        final updated = await api.request(
          'PATCH',
          'products/$id',
          body: {'name': 'Uji Integrasi Revisi $stamp'},
        );
        expect(updated['name'], contains('Revisi'));

        final detail = await api.request('GET', 'products/$id');
        expect(detail['id'], id);

        final deleted = await api.request('DELETE', 'products/$id');
        expect(deleted['action'], anyOf('DELETED', 'DEACTIVATED'));

        final remaining = await api.request('GET', 'products') as List;
        expect(remaining.where((row) => row['id'] == id), isEmpty);
      });

      test('Logout mencabut refresh token sesi', () async {
        final session = await _login(cfg, email!, password!);
        final logout = await http.post(
          cfg.auth.replace(path: '/auth/v1/logout'),
          headers: {
            'apikey': cfg.publicKey,
            'Authorization': 'Bearer ${session['access_token']}',
          },
        );
        expect(logout.statusCode, anyOf(200, 204));
        final refresh = await http.post(
          cfg.auth.replace(
            path: '/auth/v1/token',
            queryParameters: {'grant_type': 'refresh_token'},
          ),
          headers: {
            'apikey': cfg.publicKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'refresh_token': session['refresh_token']}),
        );
        expect(refresh.statusCode, 400);
      });

      test(
        'Sesi tidak valid ditolak dan kegagalan koneksi dipetakan',
        () async {
          final rejected = TeaTimeApi(cfg, () => 'token-palsu');
          await expectLater(
            rejected.request('GET', 'me'),
            throwsA(isA<ApiError>().having((e) => e.status, 'status', 401)),
          );
          final offline = TeaTimeApi(
            AppConfig(
              Uri.parse('http://127.0.0.1:9/api/v1'),
              cfg.auth,
              cfg.publicKey,
            ),
            () => token,
          );
          await expectLater(
            offline.request('GET', 'me'),
            throwsA(isA<ApiError>().having((e) => e.status, 'status', 0)),
          );
        },
      );
    },
    skip: ready
        ? false
        : 'Set TEATIME_OWNER_EMAIL dan TEATIME_OWNER_PASSWORD untuk tes live.',
  );
}
