import 'dart:convert';

import 'package:dormcart/features/catalog/data/fake_catalog_repository.dart';
import 'package:dormcart/features/plans/model/plan.dart';
import 'package:dormcart/features/plans/state/plans_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../data/http_plan_repository_test.dart';

void main() {
  test('save on an empty plan shows the new line from the server', () async {
    final rows = <Map<String, Object?>>[];
    final repo = repoWith((request) async {
      if (request.method == 'GET') return http.Response(jsonEncode(rows), 200);
      final row = {...jsonDecode(request.body) as Map<String, Object?>};
      row['id'] = '${rows.length + 1}';
      rows.add(row);
      return http.Response(jsonEncode(row), 201);
    });
    final notifier = PlansNotifier(
      repo,
      FakeCatalogRepository(delay: Duration.zero),
    );

    await notifier.load();
    expect(notifier.lines, isEmpty);

    await notifier.save(
      Plan.draft(
        productId: 3,
        productTitle: 'Powder Canister',
      ).copyWith(dueDate: DateTime(2026, 12, 25)),
    );

    expect(notifier.lines.single.plan.productTitle, 'Powder Canister');
  });
}
