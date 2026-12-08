import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/development.dart';
import 'package:teatime_apk_ui/records.dart';
class FilterApi extends DevelopmentApi{
  Map<String,String>? last;
  @override
  Future<dynamic> request(String method,String path,{Map<String,String>? query,Json? body,String? intent})async{
    last=query;return <Json>[];
  }
}
void main(){
  testWidgets('Filter riwayat diterapkan dan dibersihkan pada request',(t)async{
    final api=FilterApi();
    await t.pumpWidget(MaterialApp(home:Scaffold(body:Records(api,'sales',const [InputSpec('invoice','Nomor')],write:false))));
    await t.pumpAndSettle();await t.tap(find.text('Filter'));await t.pumpAndSettle();
    await t.tap(find.byType(DropdownButton<String>).last);await t.pumpAndSettle();
    await t.tap(find.text('QRIS').last);await t.pumpAndSettle();
    await t.tap(find.text('Terapkan'));await t.pumpAndSettle();
    expect(api.last?['payment_method'],'QRIS');
    await t.tap(find.text('Filter (1)'));await t.pumpAndSettle();
    await t.tap(find.text('Reset filter'));await t.pumpAndSettle();expect(api.last?.containsKey('payment_method'),false);
  });
}
