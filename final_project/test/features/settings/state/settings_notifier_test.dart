import 'package:dormcart/features/plans/model/plan_filter.dart';
import 'package:dormcart/features/settings/data/prefs_settings_repository.dart';
import 'package:dormcart/features/settings/state/settings_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<SettingsNotifier> fresh() async => SettingsNotifier(
    PrefsSettingsRepository(await SharedPreferences.getInstance()),
  );

  test('defaults on the first launch', () async {
    final s = await fresh();
    expect(s.darkMode, isFalse);
    expect(s.settings.onboardingSeen, isFalse);
    expect(s.settings.defaultFilter, PlanFilter.all);
  });

  test('dark mode, filter, onboarding and photo survive a restart', () async {
    final s = await fresh();
    await s.setDarkMode(true);
    await s.setDefaultFilter(PlanFilter.toBuy);
    await s.completeOnboarding();
    await s.setPhotoPath('/docs/profile.jpg');

    final restarted = await fresh();
    expect(restarted.darkMode, isTrue);
    expect(restarted.settings.defaultFilter, PlanFilter.toBuy);
    expect(restarted.settings.onboardingSeen, isTrue);
    expect(restarted.settings.photoPath, '/docs/profile.jpg');
  });
}
