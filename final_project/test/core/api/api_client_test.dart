import 'dart:async';
import 'dart:io';

import 'package:dormcart/core/api/api_client.dart';
import 'package:dormcart/core/api/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/memory_secure_store.dart';

ApiClient clientFor(
  MockClientHandler handler, {
  String? token,
  Duration timeout = const Duration(seconds: 10),
}) => ApiClient(
  MockClient(handler),
  host: 'api.test',
  store: MemorySecureStore(token),
  timeout: timeout,
);

void main() {
  test(
    '200 is decoded and the Bearer token is added from secure storage',
    () async {
      late http.Request sent;
      final client = clientFor((request) async {
        sent = request;
        return http.Response('{"ok": true}', 200);
      }, token: 'abc');

      final body = await client.get('/things', query: {'q': 'lamp'});

      expect(body, {'ok': true});
      expect(sent.headers['Authorization'], 'Bearer abc');
      expect(sent.url.toString(), 'https://api.test/things?q=lamp');
    },
  );

  test('401 → UnauthorizedException', () {
    final client = clientFor((_) async => http.Response('', 401));
    expect(client.get('/x'), throwsA(isA<UnauthorizedException>()));
  });

  test('404 → NotFoundException', () {
    final client = clientFor((_) async => http.Response('Not found', 404));
    expect(client.get('/x'), throwsA(isA<NotFoundException>()));
  });

  test('500 → ServerException with the status', () {
    final client = clientFor((_) async => http.Response('oops', 500));
    expect(
      client.get('/x'),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
  });

  test('400 → RequestException with the server message', () {
    final client = clientFor(
      (_) async => http.Response('{"message":"Invalid credentials"}', 400),
    );
    expect(
      client.get('/x'),
      throwsA(
        isA<RequestException>().having(
          (e) => e.message,
          'message',
          'Invalid credentials',
        ),
      ),
    );
  });

  test('SocketException → NoConnectionException', () {
    final client = clientFor((_) async => throw const SocketException('down'));
    expect(client.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test(
    'a server that never answers → NoConnectionException after the timeout',
    () {
      final never = Completer<http.Response>();
      final client = clientFor(
        (_) => never.future,
        timeout: const Duration(milliseconds: 50),
      );
      expect(client.get('/x'), throwsA(isA<NoConnectionException>()));
    },
  );

  test('a body that is not JSON → BadResponseException', () {
    final client = clientFor((_) async => http.Response('<html>', 200));
    expect(client.get('/x'), throwsA(isA<BadResponseException>()));
  });

  test('POST must answer 201', () {
    final client = clientFor((_) async => http.Response('{}', 200));
    expect(client.post('/x', {'a': 1}), throwsA(isA<BadResponseException>()));
  });
}
