import 'dart:io';

import 'package:teatime_apk_ui/main.dart';

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/development.dart';
import 'package:teatime_apk_ui/pos.dart';

void main() {
  for (final width in [320.0, 360.0, 390.0, 640.0]) {
    testWidgets('Katalog ke keranjang pada lebar $width dan teks besar', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width, 850);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: const DevelopmentHome(),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Kasir').last);
      await t.pumpAndSettle();
      await t.ensureVisible(find.byTooltip('Tambah Teh melati contoh'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Tambah Teh melati contoh'));
      await t.pump();
      await t.tap(find.textContaining('Keranjang · 1 botol'));
      await t.pumpAndSettle();
      expect(find.byType(CartPage), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('Render katalog contoh untuk dokumentasi', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    const capture = bool.fromEnvironment('CAPTURE_SCREEN');
    if (capture) {
      await t.runAsync(() async {
        final font = File(
          '${Platform.environment['WINDIR']}/Fonts/segoeui.ttf',
        );
        final loader = FontLoader('Roboto')
          ..addFont(
            Future.value(ByteData.sublistView(await font.readAsBytes())),
          );
        await loader.load();
        final icons = FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
        await icons.load();
      });
    }
    final key = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: teaTheme(),
          home: const DevelopmentHome(),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Kasir').last);
    await t.pumpAndSettle();
    expect(find.text('Teh melati contoh'), findsOneWidget);
    if (capture) {
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await t.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('docs/catalog-demo.png')
            .writeAsBytes(png!.buffer.asUint8List());
        image.dispose();
      });
    }
  });
}
