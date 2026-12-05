import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

// Единственный класс, который трогает провод: адрес, заголовки, таймаут,
// статусы и JSON. Репозитории получают уже Dart-объекты или ApiException.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this.store,
    this.onUnauthorized,
  });

  // Для main.dart: настоящий http.Client создаётся здесь, чтобы package:http
  // импортировался только в core/api и репозиториях (tool/check_layers.sh).
  ApiClient.live({
    required String host,
    SecureStore? store,
    void Function()? onUnauthorized,
  }) : this(
         http.Client(),
         host: host,
         store: store,
         onUnauthorized: onUnauthorized,
       );

  final http.Client _client;
  final String host;

  // null для чужого API (Open Library): токен уходит только на наш бэкенд.
  final SecureStore? store;

  // main.dart передаёт сюда выход из аккаунта: 401 от сервера → экран входа.
  final void Function()? onUnauthorized;

  static const timeout = Duration(seconds: 10);

  Future<Object?> getJson(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> postJson(String path, Object body) =>
      _send('POST', path, body: body, ok: const {201});

  Future<Object?> putJson(String path, Object body) =>
      _send('PUT', path, body: body);

  Future<void> delete(String path) =>
      _send('DELETE', path, ok: const {200, 204});

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Set<int> ok = const {200},
  }) async {
    final request = http.Request(method, Uri.https(host, path, query))
      ..headers['Accept'] = 'application/json';
    if (await store?.readToken() case final token?) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final watch = Stopwatch()..start();
    final http.Response res;
    try {
      res = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    // Только debug и без заголовков — токен в лог не попадает никогда.
    if (kDebugMode) {
      log(
        '$method $path → ${res.statusCode} (${watch.elapsedMilliseconds} ms)',
        name: 'api',
      );
    }
    _check(res.statusCode, ok);
    return _decode(res.body);
  }

  void _check(int status, Set<int> ok) {
    if (ok.contains(status)) return;
    if (status == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    throw BadResponseException('unexpected status $status');
  }

  Object? _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException catch (e) {
      throw BadResponseException('invalid JSON: ${e.message}');
    }
  }
}
