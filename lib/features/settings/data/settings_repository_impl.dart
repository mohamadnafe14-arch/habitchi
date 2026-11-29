import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._initializer);

  final HiveInitializer _initializer;

  @override
  AppSettings read() {
    return _initializer.settingsBox.get(HiveBoxNames.settings) ??
        AppSettings.initial;
  }

  @override
  Future<void> write(AppSettings settings) {
    return _initializer.settingsBox.put(HiveBoxNames.settings, settings);
  }
}
