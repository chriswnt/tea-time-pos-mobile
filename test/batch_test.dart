import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/development.dart';
import 'package:teatime_apk_ui/production.dart';
class BatchApi extends DevelopmentApi{
  final calls=<String>[];
  @override
  Future<dynamic> request(String method,String path,{Map<String,String>? query,Json? body,String? intent})async{
    calls.add('$method $path');return {};
  }
}
void main(){
  testWidgets('Posting batch memerlukan konfirmasi dan satu aksi server',(t)async{
    final api=BatchApi();
    await t.pumpWidget(MaterialApp(home:BatchDetail(api,{'id':'b','status':'DRAFT','can_post':true},post:true)));
    await t.tap(find.text('Posting produksi'));await t.pumpAndSettle();expect(api.calls,isEmpty);
    await t.tap(find.text('Posting'));await t.pumpAndSettle();expect(api.calls,['POST production/b/post']);
  });
}
