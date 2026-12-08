import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/capital.dart';
import 'package:teatime_apk_ui/development.dart';
class MemberApi extends DevelopmentApi{
  @override
  Future<dynamic> request(String method,String path,{Map<String,String>? query,Json? body,String? intent})async =>
    query?['page']=='1' ? List.generate(100,(i)=>{'id':'$i','name':'Anggota $i'}) : [{'id':'x','name':'Terakhir'}];
}
void main(){
  test('Pilihan anggota meliputi halaman sesudah seratus entri',()async{
    final members=await choicesFrom(MemberApi(),'members');
    expect(members.length,101);expect(members['x'],'Terakhir');
  });
}
