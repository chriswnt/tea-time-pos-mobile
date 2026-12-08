import 'package:flutter/material.dart';
import 'api.dart';
import 'capital.dart';
import 'data_view.dart';
import 'finance.dart';

class ProductionForm extends StatefulWidget{
  const ProductionForm(this.api,{super.key});final BusinessApi api;
  @override
  State<ProductionForm> createState()=>_ProductionFormState();
}
class _ProductionFormState extends State<ProductionForm>{
  final form=GlobalKey<FormState>();
  String? product,recipe,error;
  List<Json> inputs=[];
  final actual=<String,num?>{};
  int? target,good,waste=0;
  String day=DateTime.now().toUtc().add(const Duration(hours:7)).toIso8601String().substring(0,10);
  bool busy=false;
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Draf produksi')),body:DataView(
    load:()=>choicesFrom(widget.api,'products'),builder:(products,_)=>Form(key:form,child:ListView(padding:const EdgeInsets.all(16),children:[
      DropdownButtonFormField<String>(initialValue:product,isExpanded:true,decoration:const InputDecoration(labelText:'Produk'),
        items:[for(final p in (products as Map<String,String>).entries) DropdownMenuItem(value:p.key,child:Text(p.value))],
        onChanged:busy?null:(p)=>setState((){product=p;recipe=null;inputs=[];actual.clear();})),
      if(product!=null) DataView(key:ValueKey(product),load:()=>widget.api.request('GET','products/${Uri.encodeComponent(product!)}/recipes'),
        builder:(list,_){
          final versions=(list is List ? list.whereType<Json>():<Json>[]).where((r)=>r['status']=='APPROVED' && r['items'] is List).toList();
          if(versions.isEmpty)return const Text('Belum ada resep disetujui dengan komposisi lengkap.');
          return DropdownButtonFormField<String>(initialValue:recipe,decoration:const InputDecoration(labelText:'Versi resep'),items:[
            for(final r in versions)DropdownMenuItem(value:r['id'].toString(),child:Text("Versi ${r['version']??r['id']}")),
          ],onChanged:busy?null:(v)=>setState((){recipe=v;final row=versions.firstWhere((r)=>r['id']==v);
              inputs=(row['items'] as List).whereType<Json>().toList();actual.clear();}));
        }),
      TextFormField(decoration:const InputDecoration(labelText:'Target botol'),keyboardType:TextInputType.number,onChanged:(s)=>target=int.tryParse(s)),
      for(final i in inputs)TextFormField(key:ValueKey((recipe,i['ingredient_id'])),decoration:InputDecoration(labelText:"Aktual ${i['ingredient_name']??i['ingredient_id']} (${i['unit']})"),
        keyboardType:const TextInputType.numberWithOptions(decimal:true),onChanged:(s)=>actual[i['ingredient_id']]=num.tryParse(s.replaceAll(',','.'))),
      TextFormField(decoration:const InputDecoration(labelText:'Hasil layak jual'),keyboardType:TextInputType.number,onChanged:(s)=>good=int.tryParse(s)),
      TextFormField(initialValue:'0',decoration:const InputDecoration(labelText:'Botol rusak'),keyboardType:TextInputType.number,onChanged:(s)=>waste=int.tryParse(s)),
      TextFormField(initialValue:day,decoration:const InputDecoration(labelText:'Tanggal produksi'),validator:(s)=>const BusinessDate().validate(s??''),onChanged:(s)=>day=s),
      if(error!=null)Text(error!),
      FilledButton(onPressed:busy?null:save,child:const Text('Simpan draf')),
    ]))));
  Future<void> save()async{
    if(!form.currentState!.validate())return;
    if(product==null||recipe==null||inputs.isEmpty||(target??0)<=0||(good??-1)<0||(waste??-1)<0||
      inputs.any((r){final n=actual[r['ingredient_id']];return n==null||!n.isFinite||n<0;})){
      setState(()=>error='Periksa resep, target, pemakaian bahan, hasil dan jumlah rusak.');return;
    }
    setState((){busy=true;error=null;});
    try{
      await widget.api.request('POST','production',body:{'product_id':product,'recipe_id':recipe,'target_qty':target,'good_qty':good,
        'waste_qty':waste,'business_date':day,'inputs':[for(final i in inputs){'ingredient_id':i['ingredient_id'],'unit':i['unit'],'qty':actual[i['ingredient_id']]}]});
      if(mounted)Navigator.pop(context,true);
    }on ApiError catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}
  }
}

class BatchDetail extends StatefulWidget{
  const BatchDetail(this.api,this.row,{super.key,required this.post});
  final BusinessApi api;final Json row;final bool post;
  @override
  State<BatchDetail> createState()=>_BatchDetailState();
}
class _BatchDetailState extends State<BatchDetail>{
  bool busy=false;String? error;
  @override
  Widget build(BuildContext context){
    final row=widget.row;
    return Scaffold(appBar:AppBar(title:const Text('Detail produksi')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Text("${row['batch_number']??'Batch'} · ${row['status']}"),Text("Produk: ${row['product_name']??'Belum tersedia'}"),
      Text("Layak jual: ${row['good_qty']??'—'} · Rusak: ${row['waste_qty']??'—'}"),
      if(row['inputs'] is List)for(final i in (row['inputs'] as List).whereType<Json>())ListTile(title:Text("${i['ingredient_name']??i['ingredient_id']}"),subtitle:Text("${i['qty']} ${i['unit']}")),
      if(error!=null)Text(error!),
      if(widget.post && row['status']=='DRAFT' && row['can_post']==true)FilledButton(onPressed:busy?null:()async{
        final confirm=await showDialog<bool>(useRootNavigator:false,context:context,builder:(ctx)=>AlertDialog(title:const Text('Posting produksi?'),
          content:const Text('Server akan mengurangi bahan dan menambah stok produk jadi.'),actions:[
            TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Kembali')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Posting'))]));
        if(confirm!=true||!mounted)return;
        setState(()=>busy=true);
        try{await widget.api.request('POST','production/${Uri.encodeComponent(row['id'])}/post',body:{});if(context.mounted)Navigator.pop(context,true);}
        on ApiError catch(e){if(mounted)setState(()=>error=e.message);}finally{if(mounted)setState(()=>busy=false);}
      },child:const Text('Posting produksi')),
    ]));
  }
}

