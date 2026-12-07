import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/model/product.dart';
import '../data/plan_repository.dart';
import '../model/plan.dart';
import '../model/plan_filter.dart';
import '../model/plan_line.dart';

class PlansNotifier extends ChangeNotifier {
  PlansNotifier(
    this._plans,
    this._catalog, {
    this.onUnauthorized,
    this._filter = PlanFilter.all,
  });

  final PlanRepository _plans;
  final CatalogRepository _catalog;
  final VoidCallback? onUnauthorized;

  List<PlanLine> _lines = const [];
  final Map<int, Product> _products = {};
  bool _loading = false;
  bool _loaded = false;
  bool _busy = false;
  ApiException? _error;
  PlanFilter _filter;

  List<PlanLine> get lines => _lines;
  bool get loading => _loading;
  bool get loaded => _loaded;

  bool get busy => _busy;
  ApiException? get error => _error;
  PlanFilter get filter => _filter;

  List<PlanLine> get visible =>
      _lines.where((l) => _filter.matches(l.plan)).toList()
        ..sort((a, b) => a.plan.dueDate.compareTo(b.plan.dueDate));

  int get toBuyCount => _lines.where((l) => !l.plan.bought).length;

  double get totalToBuy =>
      _lines.where((l) => !l.plan.bought).fold(0, (sum, l) => sum + l.total);

  double get totalBought =>
      _lines.where((l) => l.plan.bought).fold(0, (sum, l) => sum + l.total);

  void setFilter(PlanFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final plans = await _plans.getAll();
      await _loadProducts(plans);
      _lines = PlanLine.join(plans, _products);
    } on ApiException catch (e) {
      _handle(e);
    }
    _loading = false;
    _loaded = true;
    notifyListeners();
  }

  Future<Plan> save(Plan plan) => _mutate(
    () => plan.id.isEmpty ? _plans.create(plan) : _plans.update(plan),
  );

  Future<void> delete(Plan plan) => _mutate(() => _plans.delete(plan.id));

  Future<Plan> toggleBought(Plan plan) =>
      _mutate(() => _plans.update(plan.copyWith(bought: !plan.bought)));

  void clear() {
    _lines = const [];
    _loaded = false;
    _error = null;
    notifyListeners();
  }

  Future<T> _mutate<T>(Future<T> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      final result = await action();
      await load();
      return result;
    } on ApiException catch (e) {
      if (e is UnauthorizedException) onUnauthorized?.call();
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _loadProducts(List<Plan> plans) async {
    final missing = {
      for (final p in plans)
        if (!_products.containsKey(p.productId)) p.productId,
    };
    await Future.wait(missing.map(_loadProduct));
  }

  Future<void> _loadProduct(int id) async {
    try {
      _products[id] = await _catalog.getById(id);
    } on ApiException catch (e) {
      // A missing price must not hide the whole plan: the line shows "—".
      if (kDebugMode) debugPrint('price for product $id unavailable: $e');
    }
  }

  void _handle(ApiException e) {
    if (e is UnauthorizedException) onUnauthorized?.call();
    _error = e;
  }
}
