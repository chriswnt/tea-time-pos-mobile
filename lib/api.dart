import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'config.dart';

import 'package:flutter/foundation.dart';

typedef Json = Map<String, dynamic>;

class ApiError implements Exception {
  const ApiError(this.status, this.code);
  final int status;
  final String code;
  String get message => switch (status) {
    401 => 'Sesi berakhir. Silakan masuk kembali.',
    403 => 'Anda tidak memiliki akses.',
    409 => 'Data berubah. Periksa kembali sebelum melanjutkan.',
    422 => 'Periksa kembali data yang diisi.',
    _ => 'Layanan gagal merespons. Silakan coba lagi.',
  };
}

class BusinessApi {
  BusinessApi(this.config, this.accessToken, {this.refreshSession});
  final Future<void> Function()? refreshSession;
  final changes = ValueNotifier<int>(0);
  final accessDenied = ValueNotifier<int>(0);
  final AppConfig config;
  final String? Function() accessToken;

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) async {
    var token = accessToken();
    if (token == null) throw const ApiError(401, 'NO_SESSION');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    Future<dynamic> send() async {
      final req = await client.openUrl(method, config.resource(path, query));
      req.followRedirects = false;
      req.headers.set('Accept', 'application/json');
      req.headers.set('Authorization', 'Bearer $token');
      if (intent != null) req.headers.set('Idempotency-Key', intent);
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(body));
      }
      final res = await req.close();
      final raw = await utf8.decoder.bind(res).join();
      final decoded = raw.isEmpty ? null : jsonDecode(raw);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        final error = decoded is Json ? decoded['error'] : null;
        throw ApiError(
          res.statusCode,
          error is Json ? '${error['code']}' : 'HTTP_ERROR',
        );
      }
      if (res.statusCode == 204) return null;
      if (decoded is! Json || !decoded.containsKey('data')) {
        throw const FormatException();
      }
      return decoded['data'];
    }

    try {
      dynamic result;
      try {
        result = await send().timeout(const Duration(seconds: 20));
      } on ApiError catch (e) {
        if (e.status == 403 && path != 'me') accessDenied.value++;
        if (e.status != 401 || refreshSession == null) rethrow;
        await refreshSession!();
        token = accessToken();
        if (token == null) throw const ApiError(401, 'NO_SESSION');
        result = await send().timeout(const Duration(seconds: 20));
      }
      if (method != 'GET') changes.value++;
      return result;
    } on ApiError {
      rethrow;
    } on Exception {
      throw const ApiError(0, 'UNCONFIRMED');
    } finally {
      client.close(force: true);
    }
  }
}
