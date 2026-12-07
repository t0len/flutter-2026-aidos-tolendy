import 'dart:convert';

import 'package:dormcart/core/api/api_client.dart';
import 'package:dormcart/core/api/api_exception.dart';
import 'package:dormcart/features/plans/data/http_plan_repository.dart';
import 'package:dormcart/features/plans/model/plan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../helpers/memory_secure_store.dart';
import '../model/plan_test.dart';

HttpPlanRepository repoWith(MockClientHandler handler) => HttpPlanRepository(
  ApiClient(
    MockClient(handler),
    host: 'x.mockapi.io',
    store: MemorySecureStore(),
  ),
  basePath: '/api/v1/plans',
);

void main() {
  test('create POSTs JSON without an id and returns the server copy', () async {
    late http.Request sent;
    final repo = repoWith((request) async {
      sent = request;
      return http.Response(jsonEncode(planJson()), 201);
    });

    final saved = await repo.create(
      Plan.draft(productId: 3, productTitle: 'Kettle'),
    );

    expect(sent.method, 'POST');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent.body), isNot(contains('id')));
    expect(saved.id, '7');
  });

  test('a wrong field type → BadResponseException naming the field', () {
    final repo = repoWith(
      (_) async =>
          http.Response(jsonEncode([planJson()..['bought'] = 'no']), 200),
    );
    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'm',
          contains('bought'),
        ),
      ),
    );
  });
}
