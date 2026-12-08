import 'package:flutter/material.dart';
import 'api.dart';
import 'data_view.dart';

class FinancialReport extends StatefulWidget {
  const FinancialReport(this.api,this.path,this.metrics,{super.key});
  final BusinessApi api;
  final String path;
  final Map<String,String> metrics;
  @override
  State<FinancialReport> createState()=>_FinancialReportState();
}
class _FinancialReportState extends State<FinancialReport> {
  late DateTimeRange period;
  @override
  void initState(){
    super.initState();
    final now=DateTime.now().toUtc().add(const Duration(hours:7));
    period=DateTimeRange(start:DateTime(now.year,now.month),end:DateTime(now.year,now.month,now.day));
  }
  String date(DateTime d)=>d.toIso8601String().substring(0,10);
  @override
  Widget build(BuildContext context){
    final from=date(period.start),to=date(period.end);
    return Column(children:[
      TextButton.icon(icon:const Icon(Icons.date_range),label:Text('$from — $to'),onPressed:()async{
        final next=await showDateRangePicker(context:context,useRootNavigator:false,firstDate:DateTime(2000),lastDate:DateTime(2100),initialDateRange:period);
        if(next!=null && mounted) setState(()=>period=next);
      }),
      Expanded(child:DataView(api:widget.api,key:ValueKey((from,to)),load:()=>widget.api.request('GET',widget.path,query:{'from':from,'to':to}),
        builder:(data,reload){
          final summary=data is Json ? data['summary']??data : null;
          if(summary is! Json) return const Center(child:Text('Ringkasan belum tersedia.'));
          return ListView(padding:const EdgeInsets.all(16),children:[
            if(data['coverage_note'] is String) Text(data['coverage_note']),
            for(final m in widget.metrics.entries) ListTile(title:Text(m.value),subtitle:Text(rupiah(summary[m.key]))),
            OutlinedButton(onPressed:reload,child:const Text('Muat ulang')),
          ]);
        })),
    ]);
  }
}
