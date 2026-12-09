import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class Tea {
  static const brown=Color(0xff503729), yellow=Color(0xffe7cb16), sand=Color(0xffede1c8),
    cream=Color(0xfffaf7f0), ink=Color(0xff26231f), muted=Color(0xff80776e),
    line=Color(0xffe5dfd5), green=Color(0xff398052), red=Color(0xffc14444);
  static const radius=BorderRadius.all(Radius.circular(10));
}
ThemeData teaTheme(){
  const colors=ColorScheme.light(primary:Tea.brown,onPrimary:Colors.white,secondary:Tea.sand,onSecondary:Tea.brown,
    tertiary:Tea.yellow,onTertiary:Tea.ink,surface:Tea.cream,onSurface:Tea.ink,onSurfaceVariant:Tea.brown,
    outline:Tea.muted,outlineVariant:Tea.line,error:Tea.red);
  const shape=RoundedRectangleBorder(borderRadius:Tea.radius);
  final outline=OutlineInputBorder(borderRadius:Tea.radius,borderSide:const BorderSide(color:Tea.line));
  return ThemeData(useMaterial3:true,fontFamily:'Inter',colorScheme:colors,scaffoldBackgroundColor:Tea.cream,
    appBarTheme:const AppBarTheme(backgroundColor:Tea.brown,foregroundColor:Colors.white,toolbarHeight:48,
      elevation:0,scrolledUnderElevation:0,titleSpacing:16,systemOverlayStyle:SystemUiOverlayStyle.light,
      titleTextStyle:TextStyle(fontFamily:'Inter',fontSize:18,fontWeight:FontWeight.w600,color:Colors.white)),
    navigationBarTheme:NavigationBarThemeData(height:64,elevation:0,backgroundColor:Tea.cream,indicatorColor:Tea.sand,
      labelTextStyle:WidgetStateProperty.all(const TextStyle(fontFamily:'Inter',fontSize:11,fontWeight:FontWeight.w600,color:Tea.ink)),
      iconTheme:WidgetStateProperty.all(const IconThemeData(size:21,color:Tea.brown))),
    filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:Tea.yellow,foregroundColor:Tea.ink,
      minimumSize:const Size(48,48),shape:shape,textStyle:const TextStyle(fontFamily:'Inter',fontWeight:FontWeight.w700,fontSize:15))),
    outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(foregroundColor:Tea.brown,minimumSize:const Size(48,48),
      side:const BorderSide(color:Tea.line),shape:shape)),
    inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:12),
      border:outline,enabledBorder:outline,focusedBorder:outline.copyWith(borderSide:const BorderSide(color:Tea.brown,width:1.5))),
    listTileTheme:const ListTileThemeData(contentPadding:EdgeInsets.symmetric(horizontal:14),iconColor:Tea.brown,
      titleTextStyle:TextStyle(fontFamily:'Inter',fontSize:15,fontWeight:FontWeight.w600,color:Tea.ink),
      subtitleTextStyle:TextStyle(fontFamily:'Inter',fontSize:13,color:Tea.brown)),
    dividerTheme:const DividerThemeData(color:Tea.line,thickness:1,space:1),
    cardTheme:const CardThemeData(color:Colors.white,elevation:0,shape:RoundedRectangleBorder(borderRadius:Tea.radius,side:BorderSide(color:Tea.line))),
  );
}

class Wordmark extends StatelessWidget{
  const Wordmark({super.key,this.size=40,this.subtitle='Point of Sale',this.start=false});
  final double size;final String subtitle;final bool start;
  @override Widget build(BuildContext context)=>Column(mainAxisSize:MainAxisSize.min,
    crossAxisAlignment:start?CrossAxisAlignment.start:CrossAxisAlignment.center,children:[
      Text('Tea Time.',style:TextStyle(fontFamily:'Cormorant Garamond',fontWeight:FontWeight.w700,fontSize:size,height:1.05,color:Tea.brown)),
      Text(subtitle,style:TextStyle(fontSize:start?9:15,letterSpacing:start?1.1:0,color:Tea.ink)),
    ]);
}

class TeaPanel extends StatelessWidget{
  const TeaPanel({super.key,required this.child,this.dark=false,this.padding=16});
  final Widget child;final bool dark;final double padding;
  @override Widget build(BuildContext context)=>Container(width:double.infinity,padding:EdgeInsets.all(padding),
    decoration:BoxDecoration(color:dark?Tea.brown:Colors.white,borderRadius:Tea.radius,border:Border.all(color:dark?Tea.brown:Tea.line)),
    child:DefaultTextStyle.merge(style:TextStyle(color:dark?Colors.white:Tea.ink),child:child));
}

class ValueLine extends StatelessWidget{
  const ValueLine(this.label,this.value,{super.key,this.strong=false,this.color});
  final String label,value;final bool strong;final Color? color;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Row(
    crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(flex:5,child:Text(label,style:TextStyle(fontWeight:strong?FontWeight.bold:FontWeight.normal))),
    const SizedBox(width:8),Flexible(flex:4,child:Align(alignment:Alignment.centerRight,child:Text(value,textAlign:TextAlign.end,
      style:TextStyle(fontWeight:FontWeight.w700,color:color))))]));
}
class TeaIcon extends StatelessWidget{
  const TeaIcon(this.icon,{super.key,this.size=38});final IconData icon;final double size;
  @override Widget build(BuildContext context)=>Container(width:size,height:size,decoration:const BoxDecoration(color:Tea.sand,borderRadius:Tea.radius),
    child:Icon(icon,size:size*.52,color:Tea.brown));
}
Future<T?> openTeaPage<T>(BuildContext context,String title,Widget body)=>Navigator.of(context).push<T>(
  MaterialPageRoute(builder:(_)=>Scaffold(appBar:AppBar(title:Text(title)),body:SafeArea(child:body))));
