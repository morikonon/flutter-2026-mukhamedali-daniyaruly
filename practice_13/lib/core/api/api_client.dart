import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._store, {http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  final SecureStore _store;
  static const host = 'jsonplaceholder.typicode.com';

  Future<Object?> getJson(String path) =>
      _send((uri, headers) => _client.get(uri, headers: headers), path);

  Future<Object?> postJson(String path, Object body) => _send(
    (uri, headers) => _client.post(
      uri,
      headers: {...headers, 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ),
    path,
  );

  Future<Object?> _send(
    Future<http.Response> Function(Uri, Map<String, String>) request,
    String path,
  ) async {
    final headers = {
      'Accept': 'application/json',
      if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
    };
    final http.Response res;
    try {
      res = await request(
        Uri.https(host, path),
        headers,
      ).timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    _check(res.statusCode);
    try {
      return jsonDecode(res.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  void _check(int status) {
    if (status >= 200 && status < 300) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    throw BadResponseException('HTTP $status');
  }
}
