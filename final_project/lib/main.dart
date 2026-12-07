import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/http_client_factory.dart';
import 'core/app/dorm_cart_app.dart';
import 'core/env.dart';
import 'core/storage/file_cache.dart';
import 'core/storage/flutter_secure_store.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/fake_auth_repository.dart';
import 'features/auth/data/http_auth_repository.dart';
import 'features/auth/state/auth_notifier.dart';
import 'features/catalog/data/catalog_repository.dart';
import 'features/catalog/data/fake_catalog_repository.dart';
import 'features/catalog/data/http_catalog_repository.dart';
import 'features/catalog/state/catalog_notifier.dart';
import 'features/plans/data/fake_plan_repository.dart';
import 'features/plans/data/http_plan_repository.dart';
import 'features/plans/data/plan_repository.dart';
import 'features/plans/state/plans_notifier.dart';
import 'features/settings/data/prefs_settings_repository.dart';
import 'features/settings/data/profile_photo_repository.dart';
import 'features/settings/state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Read before runApp: no flash of the wrong theme or the wrong screen.
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsNotifier(PrefsSettingsRepository(prefs));
  const store = FlutterSecureStore();

  final AuthRepository authRepo;
  final CatalogRepository catalogRepo;
  final PlanRepository planRepo;
  if (Env.useFakes) {
    authRepo = FakeAuthRepository(store);
    catalogRepo = FakeCatalogRepository();
    planRepo = FakePlanRepository();
  } else {
    final client = createHttpClient();
    final catalogApi = ApiClient(client, host: Env.catalogHost, store: store);
    final plansApi = ApiClient(client, host: Env.plansHost, store: store);
    authRepo = HttpAuthRepository(catalogApi, store);
    catalogRepo = HttpCatalogRepository(
      catalogApi,
      FileCache(getApplicationDocumentsDirectory),
    );
    planRepo = HttpPlanRepository(plansApi, basePath: Env.plansPath);
  }

  final auth = AuthNotifier(authRepo);
  await auth.restore();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: auth),
        Provider<CatalogRepository>.value(value: catalogRepo),
        Provider(create: (_) => ProfilePhotoRepository()),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogNotifier(catalogRepo, onUnauthorized: auth.sessionExpired),
        ),
        ChangeNotifierProvider(
          create: (_) => PlansNotifier(
            planRepo,
            catalogRepo,
            onUnauthorized: auth.sessionExpired,
            filter: settings.settings.defaultFilter,
          ),
        ),
      ],
      child: const DormCartApp(),
    ),
  );
}
