import 'package:flutter/material.dart';
import 'api.dart';
import 'data_view.dart';

class ExpenseDetail extends StatefulWidget {
  const ExpenseDetail(this.api,this.id,{super.key,required this.reverse});
  final BusinessApi api;
  final String id;
  final bool reverse;
  @override
  State<ExpenseDetail> createState()=>_ExpenseDetailState();
}
class _ExpenseDetailState extends State<ExpenseDetail>{
  bool busy=false;
  String get path=>'expenses/${Uri.encodeComponent(widget.id)}';
  Future<void> reverse()async{
    var reason='';
    final confirmed=await showDialog<bool>(useRootNavigator:false,context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,update)=>
      AlertDialog(title:const Text('Balikkan pengeluaran?'),content:TextField(decoration:const InputDecoration(labelText:'Alasan pembalikan'),
        onChanged:(s)=>update(()=>reason=s.trim())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Kembali')),
        FilledButton(onPressed:reason.isEmpty?null:()=>Navigator.pop(ctx,true),child:const Text('Konfirmasi pembalikan'))])));
    if(confirmed!=true || !mounted || busy) return;
    setState(()=>busy=true);
    try{await widget.api.request('POST','$path/reverse',body:{'reason':reason});}
    on ApiError catch(e){if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.message)));}
    finally{if(mounted) setState(()=>busy=false);}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Detail pengeluaran')),
    body:DataView(api:widget.api,load:()=>widget.api.request('GET',path),builder:(row,refresh){
      if(row is! Json)return const Center(child:Text('Pengeluaran tidak tersedia.'));
      return ListView(padding:const EdgeInsets.all(16),children:[
        Text('${row['description']??'Pengeluaran'}',style:Theme.of(context).textTheme.titleLarge),
        Text(rupiah(row['amount'])),Text('${row['business_date']??''} · ${row['status']??'Status belum tersedia'}'),
        for(final field in const {'category_name':'Kategori','account_name':'Akun','notes':'Catatan'}.entries)
          if(row[field.key]!=null) ListTile(title:Text(field.value),subtitle:Text('${row[field.key]}')),
        if(widget.reverse && row['status']=='POSTED') OutlinedButton(onPressed:busy?null:reverse,child:const Text('Balikkan pengeluaran')),
      ]);
    }));
}
