import 'package:shared_preferences/shared_preferences.dart';

import '../../plans/model/plan_filter.dart';
import '../model/app_settings.dart';
import 'settings_repository.dart';

class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  static const _dark = 'dark_mode';
  static const _filter = 'default_filter';
  static const _onboarding = 'onboarding_seen';
  static const _photo = 'photo_path';

  final SharedPreferences _prefs;

  @override
  AppSettings load() => AppSettings(
    darkMode: _prefs.getBool(_dark) ?? false,
    defaultFilter: PlanFilter.fromName(_prefs.getString(_filter)),
    onboardingSeen: _prefs.getBool(_onboarding) ?? false,
    photoPath: _prefs.getString(_photo),
  );

  @override
  Future<void> save(AppSettings s) async {
    await _prefs.setBool(_dark, s.darkMode);
    await _prefs.setString(_filter, s.defaultFilter.name);
    await _prefs.setBool(_onboarding, s.onboardingSeen);
    final photo = s.photoPath;
    if (photo == null) {
      await _prefs.remove(_photo);
    } else {
      await _prefs.setString(_photo, photo);
    }
  }
}
