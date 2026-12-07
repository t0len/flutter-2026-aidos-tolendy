abstract final class Env {
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  static const String name = String.fromEnvironment(
    'ENV_NAME',
    defaultValue: 'dev',
  );

  static const String catalogHost = String.fromEnvironment(
    'CATALOG_HOST',
    defaultValue: 'dummyjson.com',
  );

  static const String plansHost = String.fromEnvironment(
    'PLANS_HOST',
    defaultValue: 'example.mockapi.io',
  );

  static const String plansPath = String.fromEnvironment(
    'PLANS_PATH',
    defaultValue: '/api/v1/plans',
  );
}
