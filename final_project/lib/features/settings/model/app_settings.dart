import '../../plans/model/plan_filter.dart';

class AppSettings {
  const AppSettings({
    this.darkMode = false,
    this.defaultFilter = PlanFilter.all,
    this.onboardingSeen = false,
    this.photoPath,
  });

  final bool darkMode;
  final PlanFilter defaultFilter;
  final bool onboardingSeen;

  final String? photoPath;

  AppSettings copyWith({
    bool? darkMode,
    PlanFilter? defaultFilter,
    bool? onboardingSeen,
    String? photoPath,
  }) => AppSettings(
    darkMode: darkMode ?? this.darkMode,
    defaultFilter: defaultFilter ?? this.defaultFilter,
    onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    photoPath: photoPath ?? this.photoPath,
  );
}
