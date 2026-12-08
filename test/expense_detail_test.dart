import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/development.dart';
import 'package:teatime_apk_ui/expense_detail.dart';
class ExpenseApi extends DevelopmentApi{
  Json? reversal;
  @override
  Future<dynamic> request(String method,String path,{Map<String,String>? query,Json? body,String? intent})async{
    if(method=='POST'){reversal=body; changes.value++;return {};}
    return {'status':reversal==null?'POSTED':'REVERSED','amount':99,'description':'Contoh'};
  }
}
void main(){
  testWidgets('Pengeluaran terposting dibalik dengan alasan dan status server',(t)async{
    final api=ExpenseApi();
    await t.pumpWidget(MaterialApp(home:ExpenseDetail(api,'e',reverse:true)));await t.pumpAndSettle();
    await t.tap(find.text('Balikkan pengeluaran'));await t.pumpAndSettle();
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed,isNull);
    await t.enterText(find.byType(TextField),'Salah pencatatan');await t.pump();
    await t.tap(find.text('Konfirmasi pembalikan'));await t.pumpAndSettle();
    expect(api.reversal,{'reason':'Salah pencatatan'});expect(find.textContaining('REVERSED'),findsOneWidget);
  });
}
