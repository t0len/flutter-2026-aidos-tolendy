import 'package:flutter/foundation.dart';

import '../../plans/model/plan_filter.dart';
import '../data/settings_repository.dart';
import '../model/app_settings.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._repository) : _settings = _repository.load();

  final SettingsRepository _repository;
  AppSettings _settings;

  AppSettings get settings => _settings;
  bool get darkMode => _settings.darkMode;

  Future<void> setDarkMode(bool value) =>
      _update(_settings.copyWith(darkMode: value));

  Future<void> setDefaultFilter(PlanFilter filter) =>
      _update(_settings.copyWith(defaultFilter: filter));

  Future<void> completeOnboarding() =>
      _update(_settings.copyWith(onboardingSeen: true));

  Future<void> setPhotoPath(String path) =>
      _update(_settings.copyWith(photoPath: path));

  Future<void> _update(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _repository.save(next);
  }
}
