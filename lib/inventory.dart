import 'package:flutter/material.dart';
import 'api.dart';

class StockCount extends StatefulWidget{
  const StockCount(this.api,this.row,{super.key});
  final BusinessApi api;final Json row;
  @override
  State<StockCount> createState()=>_StockCountState();
}
class _StockCountState extends State<StockCount>{
  num? count;
  String reason='';
  String? error;
  bool busy=false,conflict=false;
  Future<void> submit()async{
    if(busy||conflict)return;
    final confirmed=await showDialog<bool>(useRootNavigator:false,context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Sesuaikan stok?'),content:Text("Saldo fisik: $count ${widget.row['unit']}. Alasan: $reason"),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Kembali')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Konfirmasi stok'))]));
    if(confirmed!=true||!mounted)return;
    setState(()=>busy=true);
    try{
      await widget.api.request('POST','inventory/adjustments',body:{
        'item_id':widget.row['item_id'],'reason':reason,
        if(widget.row['item_type']!=null)...{
          'item_type':widget.row['item_type'],'actual_qty':count,'expected_qty':widget.row['balance'],
        }else...{'unit':widget.row['unit'],'physical_quantity':count},
        if(widget.row['version']!=null)'version':widget.row['version'],
      });
      if(mounted)Navigator.pop(context,true);
    }on ApiError catch(e){if(mounted)setState((){conflict=e.status==409||e.status==0;error=conflict?'Periksa kembali saldo dan mutasi sebelum menyesuaikan stok.':e.message;});}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override
  Widget build(BuildContext context){
    final balance=widget.row['balance'],unit=widget.row['unit'];
    final valid=count!=null && count!.isFinite && count!>=0 && reason.isNotEmpty && balance is num && widget.row['item_id']!=null;
    return Scaffold(appBar:AppBar(title:const Text('Penyesuaian stok')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Text("${widget.row['name']??'Barang'}",style:Theme.of(context).textTheme.titleLarge),
      Text("Saldo sistem: ${balance??'Belum dikonfigurasi'} ${unit??''}"),
      TextField(enabled:!busy&&!conflict,decoration:InputDecoration(labelText:'Jumlah fisik ($unit)'),keyboardType:const TextInputType.numberWithOptions(decimal:true),
        onChanged:(s)=>setState(()=>count=num.tryParse(s.replaceAll(',','.')))),
      if(count!=null && count!.isFinite && balance is num)Text('Selisih: ${count!-balance} $unit'),
      TextField(enabled:!busy&&!conflict,decoration:const InputDecoration(labelText:'Alasan'),onChanged:(s)=>setState(()=>reason=s.trim())),
      if(error!=null)Text(error!),
      FilledButton(onPressed:valid&&!busy&&!conflict?submit:null,child:const Text('Sesuaikan stok')),
    ]));
  }
}
