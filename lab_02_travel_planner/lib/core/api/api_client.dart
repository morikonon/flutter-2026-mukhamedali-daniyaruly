import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

// Единственный класс, который знает про HTTP: URL, заголовки, таймаут, коды ответа.
class ApiClient {
  // null → настоящий http.Client; в тестах сюда передаётся MockClient.
  // Так main.dart не импортирует package:http (R10).
  // store == null → публичный API без токена: лишний Authorization в браузере
  // вызывает CORS-preflight, который countries.dev не пропускает.
  ApiClient(http.Client? client, {required this.host, this._store})
    : _client = client ?? http.Client();

  final http.Client _client;
  final SecureStore? _store;
  final String host;

  static const timeout = Duration(seconds: 10);
  static const _json = {'Content-Type': 'application/json'};

  Future<Object?> getJson(String path, {Map<String, String>? query}) => _send(
    'GET',
    Uri.https(host, path, query),
    (uri, h) => _client.get(uri, headers: h),
  );

  Future<Object?> postJson(String path, Object body) => _send(
    'POST',
    Uri.https(host, path),
    (uri, h) =>
        _client.post(uri, headers: {...h, ..._json}, body: jsonEncode(body)),
    ok: const {201},
  );

  Future<Object?> putJson(String path, Object body) => _send(
    'PUT',
    Uri.https(host, path),
    (uri, h) =>
        _client.put(uri, headers: {...h, ..._json}, body: jsonEncode(body)),
  );

  Future<void> delete(String path) => _send(
    'DELETE',
    Uri.https(host, path),
    (uri, h) => _client.delete(uri, headers: h),
    ok: const {200, 204},
  );

  Future<Object?> _send(
    String method,
    Uri uri,
    Future<http.Response> Function(Uri, Map<String, String>) request, {
    Set<int> ok = const {200},
  }) async {
    // Токен добавляется здесь, поэтому ни репозиторий, ни экран его не видят.
    final headers = {
      'Accept': 'application/json',
      if (await _store?.readToken() case final t?) 'Authorization': 'Bearer $t',
    };
    final watch = Stopwatch()..start();
    final http.Response res;
    try {
      res = await request(uri, headers).timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    // В release kDebugMode — константа false, и компилятор вырезает лог целиком.
    if (kDebugMode) {
      log(
        '$method ${uri.path} → ${res.statusCode} (${watch.elapsedMilliseconds} ms)',
        name: 'api',
      );
    }
    _check(res.statusCode, ok);
    // bodyBytes + utf8: без charset в заголовке http декодировал бы как latin1 (₸, € ломаются)
    return _decode(utf8.decode(res.bodyBytes));
  }

  void _check(int status, Set<int> ok) {
    if (ok.contains(status)) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) throw ClientErrorException(status);
    throw BadResponseException('expected $ok, got $status');
  }

  Object? _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException catch (e) {
      throw BadResponseException('not JSON: ${e.message}');
    }
  }
}
