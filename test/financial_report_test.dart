import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/development.dart';
import 'package:teatime_apk_ui/financial_report.dart';
class CashApi extends DevelopmentApi{
  @override
  Future<dynamic> request(String method,String path,{Map<String,String>? query,Json? body,String? intent}) async =>
    {'summary':{'closing_balance':1234},'coverage_note':'Saldo awal belum diverifikasi'};
}
void main(){
  testWidgets('Arus kas memakai saldo dari API dan menandai angka yang belum tersedia',(t)async{
    await t.pumpWidget(MaterialApp(home:Scaffold(body:FinancialReport(CashApi(),'reports/cash-flow',const {
      'opening_balance':'Saldo awal','closing_balance':'Saldo akhir',
    }))));
    await t.pumpAndSettle();
    expect(find.text('Rp1.234'),findsOneWidget);
    expect(find.text('Belum dikonfigurasi'),findsOneWidget);
    expect(find.text('Saldo awal belum diverifikasi'),findsOneWidget);
  });
}
