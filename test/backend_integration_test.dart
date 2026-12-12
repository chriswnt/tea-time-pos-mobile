import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/backend_api.dart';
import 'package:teatime_apk_ui/config.dart';
import 'package:teatime_apk_ui/staff.dart';
import 'package:uuid/uuid.dart';

void main() {
  final backend = Directory(
    Platform.environment['TEATIME_BE_DIR'] ?? '../teatime_api_be',
  );
  test(
    'Klien Flutter memakai router Express dan database pengujian terisolasi',
    () async {
      final server = await Process.start('node', [
        '--input-type=module',
        '-e',
        r"""
      import { createTestContext, DEMO_USERS } from './tests/support/testApp.js';
      import { createApp } from './src/app.js';
      import { createSupabaseVerifier } from './src/auth/verifier.js';
      import { createLogger } from './src/config/logger.js';
      import { SignJWT } from 'jose';
      import { randomBytes } from 'node:crypto';
      const ctx = await createTestContext();
      await ctx.db.query('CREATE SCHEMA auth');
      await ctx.db.query('CREATE TABLE auth.users (id uuid, email text, email_confirmed_at timestamptz, deleted_at timestamptz)');
      await ctx.db.query("INSERT INTO auth.users VALUES (gen_random_uuid(), 'staff@example.invalid', now(), null)");
      const config = {...ctx.config,supabaseJwtSecret:randomBytes(32).toString('hex')};
      const app = createApp({config,db:ctx.db,verifier:createSupabaseVerifier(config),logger:createLogger(config)});
      const tokens = {};
      for (const [name,user] of Object.entries(DEMO_USERS)) {
        tokens[name] = await new SignJWT({email:user.email}).setProtectedHeader({alg:'HS256'})
          .setSubject(user.id).setAudience(config.supabaseJwtAudience).setIssuer(config.supabaseJwtIssuer)
          .setExpirationTime('5m').sign(new TextEncoder().encode(config.supabaseJwtSecret));
      }
      const server = app.listen(0, '127.0.0.1', () => {
        console.log(JSON.stringify({port:server.address().port,tokens}));
      });
      process.stdin.resume();
      process.stdin.on('end', () => server.close(async () => { await ctx.close(); process.exit(0); }));
    """,
      ], workingDirectory: backend.path);
      addTearDown(() async {
        await server.stdin.close();
        server.kill();
        await server.exitCode;
      });
      server.stderr.drain<void>();
      final line = await server.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .firstWhere((s) => s.startsWith('{"port"'));
      final fixture = jsonDecode(line);
      final base = Uri.parse('http://127.0.0.1:${fixture['port']}/api/v1');
      final config = AppConfig(base, base, 'test');
      TeaTimeApi client(String role) =>
          TeaTimeApi(config, () => fixture['tokens'][role]);
      final owner = client('owner'),
          cashier = client('cashier'),
          finance = client('finance');
      final purchases = await owner.request(
        'GET',
        'purchases',
        query: {'limit': '2'},
      );
      final (firstPage, hasMore) = await owner.readPage('purchases', 1, 1, {});
      expect(firstPage, (purchases as List).take(1).toList());
      expect(hasMore, purchases.length > 1);
      final profiles = await Future.wait([
        for (final api in [owner, cashier, finance]) api.request('GET', 'me'),
      ]);
      expect(Staff(profiles[0]).can('products.write'), isTrue);
      expect(Staff(profiles[1]).can('sales.checkout'), isTrue);
      expect(Staff(profiles[1]).can('reports.sales'), isFalse);
      expect(Staff(profiles[2]).can('expenses.write'), isTrue);
      expect(profiles[1]['checkout']['payment_methods'], contains('CASH'));
      expect(profiles[2]['expense_categories'], isNotEmpty);
      final denied = throwsA(
        isA<ApiError>().having((e) => e.status, 'status', 403),
      );
      await expectLater(cashier.request('GET', 'reports/profit-loss'), denied);
      await expectLater(cashier.request('GET', 'users'), denied);
      final newStaff = {
        'name': 'Staf uji',
        'role': 'CASHIER',
        'email': 'staff@example.invalid',
      };
      await expectLater(
        finance.request('POST', 'users', body: newStaff),
        denied,
      );
      expect(
        (await owner.request('POST', 'users', body: newStaff))['active'],
        isTrue,
      );
      await expectLater(
        owner.request('POST', 'users', body: newStaff),
        throwsA(isA<ApiError>().having((e) => e.status, 'status', 409)),
      );
      expect(await owner.request('GET', 'users'), hasLength(4));
      expect(
        await owner.request(
          'GET',
          'reports/export',
          query: {'report': 'sales', 'format': 'csv'},
        ),
        isA<String>(),
      );
      var token = 'expired';
      final renewed = TeaTimeApi(
        config,
        () => token,
        refreshSession: () async {
          token = fixture['tokens']['cashier'];
        },
      );
      final products = await renewed.request(
        'GET',
        'products',
        query: {'status': 'active', 'q': ''},
      ) as List;
      final product = products.first;
      final key = const Uuid().v4();
      final body = {
        'items': [
          {'product_id': product['id'], 'qty': 1},
        ],
        'ktm': false,
        'payment_method': 'CASH',
        'amount_received': product['selling_price'],
        'expected_total': product['selling_price'],
      };
      final sale = await cashier.request(
        'POST',
        'sales/checkout',
        body: body,
        intent: key,
      );
      expect(sale['invoice'], isNotEmpty);
      expect(sale['net_total'], product['selling_price']);
      expect(
        (await cashier.request(
          'POST',
          'sales/checkout',
          body: body,
          intent: key,
        ))['id'],
        sale['id'],
      );
      final settings = await owner.request('GET', 'settings');
      final changed = await owner.request(
        'PATCH',
        'settings',
        body: {
          'brand_name': 'Tea Time Uji',
          'inventory_mode': 'ENABLED',
          'expected_revision': settings['revision'],
        },
      );
      expect(changed['business_name'], 'Tea Time Uji');
      final ingredients = await owner.request('GET', 'ingredients') as List;
      final ingredient = ingredients.first;
      final purchase = await finance.request(
        'POST',
        'purchases',
        body: {
          'supplier': 'Pemasok uji',
          'business_date': '2026-12-09',
          'items': [
            {
              'ingredient_id': ingredient['id'],
              'qty': 2,
              'unit': ingredient['base_unit'],
              'unit_price': 100,
            },
          ],
        },
      );
      expect(purchase['total'], 200);
      final received = await finance.request(
        'POST',
        "purchases/${purchase['id']}/receive",
        body: {},
      );
      expect(received['receipt_status'], 'RECEIVED');
      final expense = await finance.request(
        'POST',
        'expenses',
        body: {
          'business_date': '2026-12-09',
          'category_id': profiles[2]['expense_categories'][0]['id'],
          'description': 'Pengujian',
          'amount': 100,
        },
      );
      expect(expense['business_date'], '2026-12-09');
      expect(
        (await finance.request(
          'POST',
          "expenses/${expense['id']}/post",
          body: {'confirmation': true},
        ))['status'],
        'POSTED',
      );
      expect(
        (await finance.request(
          'POST',
          "expenses/${expense['id']}/reverse",
          body: {'reason': 'Pengujian'},
        ))['status'],
        'REVERSED',
      );
      await owner.request(
        'POST',
        "products/${product['id']}/recipes",
        body: {
          'yield_qty': 1,
          'items': [
            {
              'ingredient_id': ingredient['id'],
              'qty': 1,
              'unit': ingredient['base_unit'],
            },
          ],
        },
      );
      final recipes = await owner.request(
        'GET',
        "products/${product['id']}/recipes",
      ) as List;
      expect(recipes, isNotEmpty);
      final calculation = await owner.request(
        'POST',
        "recipes/${recipes.first['id']}/calculate",
        body: {},
      );
      expect(calculation['unit_cost'], isA<int>());
      for (final path in [
        'dashboard',
        'products',
        'ingredients',
        'inventory',
        'inventory/movements',
        'purchases',
        'production',
        'capital',
        'members',
        'cash/accounts',
        'cash/movements',
        'expenses',
        'settings',
        'reports/sales',
        'reports/profit-loss',
        'reports/cash-flow',
        'reports/capital',
      ]) {
        expect(await owner.request('GET', path), isNotNull, reason: path);
      }
    },
    skip: File('${backend.path}/node_modules/vitest/package.json').existsSync()
        ? false
        : 'Siapkan repo backend beserta npm dependencies.',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
