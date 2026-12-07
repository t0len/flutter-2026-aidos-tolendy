import 'dart:convert';
import 'dart:io';

import 'package:dormcart/core/api/api_client.dart';
import 'package:dormcart/core/api/api_exception.dart';
import 'package:dormcart/core/storage/file_cache.dart';
import 'package:dormcart/features/catalog/data/http_catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../helpers/memory_secure_store.dart';
import '../model/product_test.dart';

void main() {
  late Directory dir;
  var online = true;
  final requested = <Uri>[];

  HttpCatalogRepository repo() {
    final client = MockClient((request) async {
      requested.add(request.url);
      if (!online) throw const SocketException('offline');
      return http.Response(
        jsonEncode({
          'products': [productJson()],
          'total': 1,
          'skip': 0,
          'limit': 20,
        }),
        200,
      );
    });
    return HttpCatalogRepository(
      ApiClient(client, host: 'dummyjson.com', store: MemorySecureStore()),
      FileCache(() async => dir),
    );
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('catalog_test');
    online = true;
    requested.clear();
  });
  tearDown(() => dir.delete(recursive: true));

  test('search goes to the API own query with paging', () async {
    await repo().fetchPage(query: 'lamp', skip: 20);
    expect(requested.single.path, '/products/search');
    expect(requested.single.queryParameters, {
      'q': 'lamp',
      'limit': '20',
      'skip': '20',
    });
  });

  test('offline: the cached first page comes back flagged as stale', () async {
    final r = repo();
    await r.fetchPage(query: '', skip: 0);
    online = false;

    final result = await r.fetchPage(query: '', skip: 0);

    expect(result.fromCache, isTrue);
    expect(result.savedAt, isNotNull);
    expect(result.page.items.single.title, 'Desk Lamp');
  });

  test('offline with no cache: NoConnectionException reaches the screen', () {
    online = false;
    expect(
      repo().fetchPage(query: '', skip: 0),
      throwsA(isA<NoConnectionException>()),
    );
  });
}
