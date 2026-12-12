import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/more.dart';
import 'package:teatime_apk_ui/staff.dart';
import 'package:teatime_apk_ui/ui/tea_form.dart';

import 'support/mock_api.dart';

void main() {
  for (final (entry, title) in [
    ('Tambah anggota', 'Tambah Anggota'),
    ('Catat setoran modal', 'Setoran modal'),
    ('Buat pembelian', 'Draf pembelian'),
    ('Buat draf produksi', 'Draf produksi'),
  ]) {
    testWidgets('Lainnya membuka $entry dengan satu AppBar', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: MorePage(
            api: MockApi(),
            staff: Staff({
              'role': 'owner',
              'permissions': ['*'],
              'features': ['capital', 'production', 'purchases'],
            }),
            history: const SizedBox(),
            logout: const SizedBox(),
          ),
        ),
      );
      final link = find.text(entry);
      await tester.scrollUntilVisible(
        link.hitTestable(),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsOneWidget);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
      );
      if (entry == 'Tambah anggota') {
        final input = find.byType(TextFormField);
        expect(
          tester.getBottomLeft(find.text('Nama anggota')).dy,
          lessThan(tester.getTopLeft(input).dy),
        );
        await tester.showKeyboard(input);
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        addTearDown(tester.view.resetViewInsets);
        await tester.pump();
        final action = find.descendant(
          of: find.byType(TeaFormAction),
          matching: find.byType(FilledButton),
        );
        expect(tester.getSize(action).height, 52);
        expect(tester.getBottomLeft(action).dy, 532);
        await tester.tap(action);
        await tester.pump();
        expect(find.text('Wajib diisi.'), findsOneWidget);
      }
    });
  }
}
