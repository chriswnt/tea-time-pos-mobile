import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/operations.dart';
import 'package:teatime_apk_ui/records.dart';

import 'support/mock_api.dart';

class PurchaseListApi extends MockApi {
  PurchaseListApi(this.count);
  final int count;
  @override
  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) async {
    if (path != 'purchases') {
      return super.request(
        method,
        path,
        query: query,
        body: body,
        intent: intent,
      );
    }
    final page = int.parse(query!['page']!);
    return [
      for (var i = (page - 1) * 20; i < page * 20 && i < count; i++)
        {'supplier': 'Pemasok $i', 'id': '$i'},
    ];
  }
}

void main() {
  for (final count in [0, 20, 21]) {
    testWidgets('Daftar pembelian dengan $count catatan', (t) async {
      final api = PurchaseListApi(count);
      final pages = operationPages(api, {
        'role': 'owner',
        'features': ['purchases'],
      }, (_) => true);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Builder(builder: pages['Pembelian']!)),
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.text('Halaman 1'),
        count <= 20 ? findsNothing : findsOneWidget,
      );
      final fab = find.byType(FloatingActionButton);
      if (count == 0) {
        expect(fab, findsNothing);
        expect(find.text('Belum ada catatan pembelian'), findsOneWidget);
        await t.tap(find.widgetWithText(FilledButton, 'Buat Pembelian'));
        await t.pumpAndSettle();
        expect(find.text('Draf pembelian'), findsOneWidget);
        await t.pageBack();
        await t.pumpAndSettle();
      } else {
        expect(fab, findsOneWidget);
        expect(
          t.widget<FloatingActionButton>(fab).backgroundColor,
          const Color(0xffe5a93b),
        );
        expect(t.widget<FloatingActionButton>(fab).shape, isA<CircleBorder>());
      }
      if (count == 21) {
        expect(
          t.getBottomLeft(find.byTooltip('Berikutnya')).dy,
          lessThan(t.getTopLeft(fab).dy),
        );
        await t.tap(find.byTooltip('Berikutnya'));
        await t.pumpAndSettle();
        expect(find.text('Halaman 2'), findsOneWidget);
        expect(find.text('Pemasok 20'), findsOneWidget);
        expect(
          t
              .widget<IconButton>(
                find.widgetWithIcon(IconButton, Icons.chevron_right),
              )
              .onPressed,
          isNull,
        );
      }
    });
  }
  testWidgets('Daftar hanya-baca memakai pull-to-refresh tanpa FAB', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Records(PurchaseListApi(0), 'purchases', const [
            InputSpec('supplier', 'Pemasok'),
          ], write: false),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Buat Pembelian'), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('Muat ulang'), findsNothing);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}
