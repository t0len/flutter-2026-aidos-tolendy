import '../model/plan.dart';

abstract interface class PlanRepository {
  Future<List<Plan>> getAll();

  Future<Plan> getById(String id);

  Future<Plan> create(Plan plan);

  Future<Plan> update(Plan plan);

  Future<void> delete(String id);
}
