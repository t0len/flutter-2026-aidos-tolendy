import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._http, {
    required this.host,
    required this._store,
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client _http;
  final SecureStore _store;
  final String host;
  final Duration timeout;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, Object body, {int expect = 201}) =>
      _send('POST', path, body: body, expect: expect);

  Future<Object?> put(String path, Object body) =>
      _send('PUT', path, body: body, expect: 200);

  Future<void> delete(String path) => _send('DELETE', path);

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    int? expect,
  }) async {
    final uri = Uri.https(host, path, query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    final token = await _store.readToken();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final stopwatch = Stopwatch()..start();
    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException('The server did not answer in time');
    } on http.ClientException catch (e) {
      throw NoConnectionException(e.message);
    }

    _log(method, uri, response.statusCode, stopwatch.elapsedMilliseconds);
    _check(uri, response);
    if (expect != null && response.statusCode != expect) {
      throw BadResponseException(
        '$method ${uri.path}: expected $expect, got ${response.statusCode}',
      );
    }
    return _decode(uri, response);
  }

  void _check(Uri uri, http.Response response) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw NotFoundException(uri.path);
    if (status >= 500) throw ServerException(status);
    throw RequestException(status, _serverMessage(response.body));
  }

  String _serverMessage(String body) {
    try {
      final json = jsonDecode(body);
      if (json is Map && json['message'] is String) {
        return json['message'] as String;
      }
      return 'Request failed';
    } on FormatException {
      return 'Request failed';
    }
  }

  Object? _decode(Uri uri, http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      throw BadResponseException('${uri.path}: not JSON (${e.message})');
    }
  }

  void _log(String method, Uri uri, int status, int ms) {
    if (kDebugMode) {
      log('$method ${uri.path} -> $status in ${ms}ms', name: 'api');
    }
  }
}
