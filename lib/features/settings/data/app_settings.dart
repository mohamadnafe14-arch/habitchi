import 'package:habitchi/core/constants/type_ids.dart';
import 'package:hive_ce/hive_ce.dart';

part 'app_settings.g.dart';

/// Persisted, feature-local settings for the settings feature.
@HiveType(typeId: TypeIds.appSettings)
class AppSettings {
  const AppSettings({
    this.onboardingComplete = false,
    this.themeModeIndex = 0,
    this.schemaVersion = 1,
  });

  @HiveField(0)
  final bool onboardingComplete;

  /// 0 = system, 1 = light, 2 = dark.
  @HiveField(1)
  final int themeModeIndex;

  @HiveField(2)
  final int schemaVersion;

  static const AppSettings initial = AppSettings();

  AppSettings copyWith({
    bool? onboardingComplete,
    int? themeModeIndex,
    int? schemaVersion,
  }) {
    return AppSettings(
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      schemaVersion: schemaVersion ?? this.schemaVersion,
    );
  }
}
