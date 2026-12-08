import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/development.dart';
import 'package:teatime_apk_ui/inventory.dart';
void main(){
  testWidgets('Penyesuaian stok memerlukan saldo, jumlah fisik dan alasan',(t)async{
    await t.pumpWidget(MaterialApp(home:StockCount(DevelopmentApi(),{'item_id':'i','balance':12,'unit':'g'})));
    await t.enterText(find.byType(TextField).first,'8');await t.pump();
    expect(find.text('Selisih: -4 g'),findsOneWidget);
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed,isNull);
    await t.enterText(find.byType(TextField).last,'Hitung ulang');await t.pump();
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed,isNotNull);
  });
}
