import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:teatime_apk_ui/api.dart';
import 'package:teatime_apk_ui/config.dart';

void main() {
  test('REST memakai token, path berversi dan envelope data', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      expect(req.uri.path, '/api/v1/me');
      expect(req.headers.value('authorization'), 'Bearer test');
      req.response.write('{"data":{"role":"cashier"}}');
      await req.response.close();
    });
    final base = Uri.parse('http://127.0.0.1:${server.port}/api/v1');
    final api = BusinessApi(AppConfig(base, base, 'test'), () => 'test');
    expect(await api.request('GET', 'me'), {'role': 'cashier'});
  });
}
