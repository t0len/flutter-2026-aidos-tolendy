import '../../../core/api/api_client.dart';
import '../../../core/api/json_field.dart';
import '../model/plan.dart';
import 'plan_repository.dart';

class HttpPlanRepository implements PlanRepository {
  HttpPlanRepository(this._client, {required this.basePath});

  final ApiClient _client;
  final String basePath;

  @override
  Future<List<Plan>> getAll() async {
    final body = await _client.get(basePath);
    return parseResponse(
      'plans',
      () => [
        for (final json in readObjectList(body, 'plans')) Plan.fromJson(json),
      ],
    );
  }

  @override
  Future<Plan> getById(String id) async {
    final body = await _client.get('$basePath/$id');
    return _parse(body);
  }

  @override
  Future<Plan> create(Plan plan) async {
    final json = plan.toJson()..remove('id');
    final body = await _client.post(basePath, json);
    return _parse(body);
  }

  @override
  Future<Plan> update(Plan plan) async {
    final body = await _client.put('$basePath/${plan.id}', plan.toJson());
    return _parse(body);
  }

  @override
  Future<void> delete(String id) => _client.delete('$basePath/$id');

  Plan _parse(Object? body) =>
      parseResponse('plan', () => Plan.fromJson(readObject(body, 'plan')));
}
