import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'http_client.dart' if (dart.library.io) 'http_client_io.dart';

import 'config.dart';

import 'package:flutter/foundation.dart';

typedef Json = Map<String, dynamic>;

class ApiError implements Exception {
  const ApiError(this.status, this.code);
  final int status;
  final String code;
  @override
  String toString() => 'ApiError($status, $code)';
  String get message => switch ((status, code)) {
    (404, _) => 'Data atau akun terverifikasi tidak ditemukan.',
    (409, 'PROFILE_EXISTS') => 'Akun ini sudah terhubung dengan profil staf.',
    (400, _) => 'Periksa kembali data yang diisi.',
    (401, _) => 'Sesi berakhir. Silakan masuk kembali.',
    (403, _) => 'Anda tidak memiliki akses.',
    (409, _) => 'Data berubah. Periksa kembali sebelum melanjutkan.',
    (422, _) => 'Periksa kembali data yang diisi.',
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

  Future<(List<Json>, bool)> readPage(
    String path,
    int page,
    int limit,
    Map<String, String> filters,
  ) async {
    Future<List<Json>> fetch(int number) async {
      final rows = await request(
        'GET',
        path,
        query: {...filters, 'limit': '$limit', 'page': '$number'},
      );
      if (rows is! List) throw const FormatException();
      return rows.whereType<Json>().toList();
    }

    final rows = await fetch(page);
    return (rows, rows.length == limit && (await fetch(page + 1)).isNotEmpty);
  }

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
  }) => sendRequest(method, path, query: query, body: body, intent: intent);

  @protected
  Future<dynamic> sendRequest(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    String? intent,
    void Function(Json)? onMeta,
  }) async {
    var token = accessToken();
    if (token == null) throw const ApiError(401, 'NO_SESSION');
    final client = createClient();
    Future<dynamic> send() async {
      final req = http.Request(method, config.resource(path, query))
        ..followRedirects = false
        ..headers['Accept'] = 'application/json'
        ..headers['Authorization'] = 'Bearer $token';
      if (intent != null) req.headers['Idempotency-Key'] = intent;
      if (body != null) {
        req.headers['Content-Type'] = 'application/json; charset=utf-8';
        req.bodyBytes = utf8.encode(jsonEncode(body));
      }
      final res = await client.send(req);
      final raw = await utf8.decoder.bind(res.stream).join();
      if (res.statusCode == 200 &&
          path == 'reports/export' &&
          res.headers['content-type']?.split(';').first.trim().toLowerCase() ==
              'text/csv') {
        return raw;
      }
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
      final meta = decoded['meta'];
      if (meta is Json) onMeta?.call(meta);
      return decoded['data'];
    }

    try {
      dynamic result;
      try {
        result = await send().timeout(const Duration(seconds: 20));
      } on ApiError catch (e) {
        if (e.status != 401 || refreshSession == null) rethrow;
        await refreshSession!();
        token = accessToken();
        if (token == null) throw const ApiError(401, 'NO_SESSION');
        result = await send().timeout(const Duration(seconds: 20));
      }
      if (method != 'GET') changes.value++;
      return result;
    } on ApiError catch (e) {
      if ((e.status == 403 || e.status == 401) && path != 'me') {
        accessDenied.value++;
      }
      rethrow;
    } on Exception {
      throw const ApiError(0, 'UNCONFIRMED');
    } finally {
      client.close();
    }
  }
}
