import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/development.dart';
import 'package:teatime_apk_ui/purchases.dart';
class PurchaseApi extends DevelopmentApi {
  Json? payload;
  @override
  Future<dynamic> request(String method,String path,{Map<String,String>? query,Json? body,String? intent})async{
    if(path=='ingredients')return <Json>[];
    expect(path,'purchases/draft');expect(method,'PATCH');payload=body;return {};
  }
}
void main(){
  testWidgets('Simpan draf pembelian tidak mengirim posting stok atau kas',(t)async{
    final api=PurchaseApi();
    await t.pumpWidget(MaterialApp(home:PurchaseDraft(api,draft:{'id':'draft','business_date':'2030-01-01','supplier':'Contoh',
      'items':[{'ingredient_id':'x','qty':2,'unit':'g','line_total':600}]})));
    await t.pumpAndSettle();await t.tap(find.text('Simpan draf'));await t.pumpAndSettle();
    expect(api.payload?['supplier'],'Contoh');expect(api.payload?['items'],hasLength(1));
  });
}
