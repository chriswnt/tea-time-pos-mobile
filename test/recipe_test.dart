import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/costing.dart';
import 'package:teatime_apk_ui/development.dart';

class RecipeApi extends DevelopmentApi {
  String? methodUsed,pathUsed;
  Json? submitted;
  @override
  Future<dynamic> request(String method,String path,{Map<String,String>? query,Json? body,String? intent})async{
    if(method=='GET') return <Json>[];
    methodUsed=method;pathUsed=path;submitted=body;return {};
  }
}
void main(){
  testWidgets('Edit draf mempertahankan komposisi dan versi tanpa approval',(t) async{
    final api=RecipeApi();
    await t.pumpWidget(MaterialApp(home:RecipeDraft(api,'recipes/d1',draft:{
      'yield_qty':4,'version':2,'items':[{'ingredient_id':'i1','name':'Bahan contoh','qty':3,'unit':'g'}],
    })));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first,'5');
    await t.tap(find.text('Simpan draf'));await t.pumpAndSettle();
    expect(api.methodUsed,'PATCH');expect(api.pathUsed,'recipes/d1');
    expect(api.submitted,{'version':2,'yield_qty':5,'items':[{'ingredient_id':'i1','qty':3,'unit':'g'}]});
  });
}
