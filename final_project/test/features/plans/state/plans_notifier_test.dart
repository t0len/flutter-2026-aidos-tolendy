import 'package:dormcart/core/api/api_exception.dart';
import 'package:dormcart/features/catalog/data/fake_catalog_repository.dart';
import 'package:dormcart/features/plans/data/fake_plan_repository.dart';
import 'package:dormcart/features/plans/model/plan_filter.dart';
import 'package:dormcart/features/plans/state/plans_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakePlanRepository plans;
  late PlansNotifier notifier;

  setUp(() {
    plans = FakePlanRepository(delay: Duration.zero);
    notifier = PlansNotifier(
      plans,
      FakeCatalogRepository(delay: Duration.zero),
    );
  });

  test('load joins plans with catalogue prices', () async {
    await notifier.load();

    expect(notifier.lines, hasLength(3));
    expect(notifier.lines.every((l) => l.product != null), isTrue);
    expect(notifier.toBuyCount, 2);
    final kettle = FakeCatalogRepository.products[1].price;
    final hangers = FakeCatalogRepository.products[8].price * 2;
    expect(notifier.totalToBuy, kettle + hangers);
  });

  test('NoConnection → the honest error; retry restores the list', () async {
    plans.failure = const NoConnectionException();
    await notifier.load();
    expect(notifier.error, isA<NoConnectionException>());

    plans.failure = null;
    await notifier.load();
    expect(notifier.error, isNull);
    expect(notifier.lines, hasLength(3));
  });

  test('delete shows the server answer, not a local guess', () async {
    await notifier.load();
    await notifier.delete(notifier.lines.first.plan);
    expect(notifier.lines, hasLength(2));

    plans.failure = const ServerException(500);
    await expectLater(
      notifier.delete(notifier.lines.first.plan),
      throwsA(isA<ServerException>()),
    );
    expect(notifier.lines, hasLength(2));
    expect(notifier.busy, isFalse);
  });

  test('the filter is a getter; the server list is not mutated', () async {
    await notifier.load();
    final before = [...notifier.lines];

    notifier.setFilter(PlanFilter.bought);

    expect(notifier.visible.map((l) => l.plan.id), ['1']);
    expect(notifier.lines, before);
  });

  test('a 401 on save calls onUnauthorized', () async {
    var expired = false;
    final n = PlansNotifier(
      plans,
      FakeCatalogRepository(delay: Duration.zero),
      onUnauthorized: () => expired = true,
    );
    await n.load();
    plans.failure = const UnauthorizedException();

    await expectLater(
      n.toggleBought(n.lines.first.plan),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(expired, isTrue);
  });
}
