import '../../../core/api/api_exception.dart';
import '../model/plan.dart';
import '../model/plan_priority.dart';
import 'plan_repository.dart';

class FakePlanRepository implements PlanRepository {
  FakePlanRepository({
    List<Plan>? seed,
    this.delay = const Duration(milliseconds: 400),
  }) : _plans = [...(seed ?? _defaultSeed)];

  static final _defaultSeed = [
    Plan(
      id: '1',
      productId: 1,
      productTitle: 'Desk Lamp 1',
      quantity: 1,
      priority: PlanPriority.high,
      dueDate: DateTime(2026, 9, 1),
      bought: true,
    ),
    Plan(
      id: '2',
      productId: 2,
      productTitle: 'Kettle 1',
      quantity: 1,
      priority: PlanPriority.medium,
      dueDate: DateTime(2027, 1, 15),
      bought: false,
      note: 'Check the dorm rules first',
    ),
    Plan(
      id: '3',
      productId: 9,
      productTitle: 'Hangers (10) 1',
      quantity: 2,
      priority: PlanPriority.low,
      dueDate: DateTime(2027, 2, 1),
      bought: false,
    ),
  ];

  final List<Plan> _plans;
  final Duration delay;
  ApiException? failure;
  int _nextId = 100;

  Future<void> _tick() async {
    await Future<void>.delayed(delay);
    final error = failure;
    if (error != null) throw error;
  }

  @override
  Future<List<Plan>> getAll() async {
    await _tick();
    return List.unmodifiable(_plans);
  }

  @override
  Future<Plan> getById(String id) async {
    await _tick();
    return _plans[_indexOf(id)];
  }

  @override
  Future<Plan> create(Plan plan) async {
    await _tick();
    final saved = plan.copyWith(id: '${_nextId++}');
    _plans.add(saved);
    return saved;
  }

  @override
  Future<Plan> update(Plan plan) async {
    await _tick();
    _plans[_indexOf(plan.id)] = plan;
    return plan;
  }

  @override
  Future<void> delete(String id) async {
    await _tick();
    _plans.removeAt(_indexOf(id));
  }

  int _indexOf(String id) {
    final index = _plans.indexWhere((p) => p.id == id);
    if (index < 0) throw NotFoundException('/plans/$id');
    return index;
  }
}
