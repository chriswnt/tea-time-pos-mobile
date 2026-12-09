import 'backend_api.dart';
import 'records.dart';
import 'package:flutter/material.dart';
import 'api.dart';
import 'data_view.dart';
import 'finance.dart';


class PurchaseDraft extends StatefulWidget {
  const PurchaseDraft(this.api,{super.key,this.draft});
  final BusinessApi api;
  final Json? draft;
  @override
  State<PurchaseDraft> createState()=>_PurchaseDraftState();
}
class _PurchaseDraftState extends State<PurchaseDraft> {
  final form=GlobalKey<FormState>();
  late String supplier,day;
  late List<Json> items;
  bool busy=false;
  String? error;
  @override
  void initState(){
    super.initState();
    supplier=widget.draft?['supplier']??'';
    day=widget.draft?['business_date']??DateTime.now().toUtc().add(const Duration(hours:7)).toIso8601String().substring(0,10);
    items=[for(final row in (widget.draft?['items'] as List? ?? []).whereType<Json>()) Map.of(row)];
  }
  Future<void> addLine(List<Json> ingredients)async{
    Json? ingredient;num? qty;int? cost;
    final line=await showDialog<Json>(useRootNavigator:false,context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>
      AlertDialog(title:const Text('Item pembelian'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButton<Json>(isExpanded:true,value:ingredient,hint:const Text('Bahan'),items:[
          for(final i in ingredients) DropdownMenuItem(value:i,child:Text("${i['name']} (${i['base_unit']})")),
        ],onChanged:(v)=>update(()=>ingredient=v)),
        TextField(decoration:const InputDecoration(labelText:'Jumlah dalam satuan dasar'),keyboardType:const TextInputType.numberWithOptions(decimal:true),
          onChanged:(s)=>update(()=>qty=num.tryParse(s.replaceAll(',','.')))),
        TextField(decoration:const InputDecoration(labelText:'Harga satuan (Rp)'),keyboardType:TextInputType.number,onChanged:(s)=>update(()=>cost=int.tryParse(s))),
      ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),
        FilledButton(onPressed:ingredient==null||qty==null||!qty!.isFinite||qty!<=0||cost==null||cost!<=0?null:()=>Navigator.pop(ctx,{
          'ingredient_id':ingredient!['id'],'ingredient_name':ingredient!['name'],'qty':qty,'unit':ingredient!['base_unit'],'unit_price':cost,'line_total':(cost! * qty!).round(),
        }),child:const Text('Tambah item'))])));
    if(line!=null && mounted)setState(()=>items.add(line));
  }
  Future<void> save()async{
    if(busy||items.isEmpty||!form.currentState!.validate())return;
    setState(()=>busy=true);
    final id=widget.draft?['id'];
    try{
      await widget.api.request(id==null?'POST':'PATCH',id==null?'purchases':'purchases/${Uri.encodeComponent(id)}',body:{
        'supplier':supplier.trim(),'business_date':day,
        'items':[for(final row in items){'ingredient_id':row['ingredient_id'],'qty':row['qty'],'unit':row['unit'],'line_total':row['line_total'], 'unit_price':row['unit_price']}],
      });
      if(mounted)Navigator.pop(context,true);
    }on ApiError catch(e){if(mounted)setState(()=>error=e.message);}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Draf pembelian')),body:DataView(
    load:()=>widget.api.request('GET','ingredients',query:{'limit':'100'}),builder:(data,reload)=>Form(key:form,child:ListView(padding:const EdgeInsets.all(16),children:[
      TextFormField(initialValue:supplier,decoration:const InputDecoration(labelText:'Pemasok'),validator:(s)=>s==null||s.trim().isEmpty?'Wajib diisi.':null,onChanged:(s)=>supplier=s),
      TextFormField(initialValue:day,decoration:const InputDecoration(labelText:'Tanggal pembelian'),validator:(s)=>const BusinessDate().validate(s??''),onChanged:(s)=>day=s),
      for(final row in items)ListTile(title:Text("${row['ingredient_name']??row['ingredient_id']} · ${row['qty']} ${row['unit']}"),
        subtitle:Text(rupiah(row['line_total'])),trailing:IconButton(tooltip:'Hapus item',onPressed:busy?null:()=>setState(()=>items.remove(row)),icon:const Icon(Icons.remove_circle_outline))),
      OutlinedButton(onPressed:busy||data is! List||data.isEmpty?null:()=>addLine(data.whereType<Json>().toList()),child:const Text('Pilih bahan')),
      Text('Total sementara: ${rupiah(items.fold<num>(0,(v,r)=>v+(r['line_total'] as num)))}'),
      if(error!=null)Text(error!),FilledButton(onPressed:busy||items.isEmpty?null:save,child:const Text('Simpan draf')),
    ]))));
}

class PurchaseDetail extends StatelessWidget{
  const PurchaseDetail(this.api,this.id,{super.key,required this.write});
  final BusinessApi api;final String id;final bool write;
  Future<void> receive(BuildContext context) async {
    final confirmed=await showDialog<bool>(context:context,useRootNavigator:false,builder:(ctx)=>AlertDialog(
      title:const Text('Terima pembelian?'),content:const Text('Semua item akan dicatat sebagai stok masuk.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Kembali')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Terima'))]));
    if(confirmed!=true || !context.mounted) return;
    try {await api.request('POST','purchases/$id/receive',body:{});}
    on ApiError catch(e){if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.message)));}
  }
  Future<void> pay(BuildContext context, Json purchase) async {
    try {
      final accounts=await api.request('GET','cash/accounts',query:{'is_active':'true'}) as List;
      if(!context.mounted) return;
      final path='purchases/$id/payments';
      await Navigator.push(context, MaterialPageRoute(builder:(_)=>RecordEditor(api,path,[
        InputSpec('account_id','Akun pembayaran',options:{
          for(final account in accounts.whereType<Json>()) if(account['opening_confirmed']==true) account['id']:account['name'],
        }),
        ExpenseAmount(),BusinessDate(),InputSpec('reference','Referensi',optional:true),
      ],null,confirmation:'Konfirmasi pembayaran penuh ${rupiah(purchase['total'])}?')));
    } on ApiError catch(e){if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.message)));}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Detail pembelian')),body:DataView(api:api,
    load:()=>api.request('GET','purchases/${Uri.encodeComponent(id)}'),builder:(p,reload){
      if(p is! Json)return const Center(child:Text('Pembelian tidak tersedia.'));
      return ListView(padding:const EdgeInsets.all(16),children:[
        Text("${p['supplier']??'Pemasok'}",style:Theme.of(context).textTheme.titleLarge),
        Text("Penerimaan: ${p['receipt_status']??'Belum tersedia'}"),Text("Pembayaran: ${p['payment_status']??'Belum tersedia'}"),
        if(p['items'] is List)for(final row in (p['items'] as List).whereType<Json>())ListTile(
          title:Text("${row['ingredient_name']??row['ingredient_id']}"),subtitle:Text("${row['qty']} ${row['unit']} · ${rupiah(row['line_total'])}")),
        ListTile(title:const Text('Total pembelian'),subtitle:Text(rupiah(p['total']))),
        ListTile(title:const Text('Sisa pembayaran'),subtitle:Text(rupiah(p['outstanding_amount']))),
        if(api is TeaTimeApi && write && !{'RECEIVED','CANCELLED'}.contains(p['receipt_status']))
          OutlinedButton(onPressed:()=>receive(context),child:const Text('Terima semua item')),
        if(api is TeaTimeApi && write && p['receipt_status']!='CANCELLED' && p['payment_status']=='UNPAID')
          OutlinedButton(onPressed:()=>pay(context,p),child:const Text('Catat pembayaran penuh')),
        if(write && p['payment_status']!='PAID' && p['status']=='DRAFT' && p['items'] is List)OutlinedButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PurchaseDraft(api,draft:p))),child:const Text('Ubah draf')),
      ]);
    }));
}

