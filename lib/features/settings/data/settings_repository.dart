import 'package:habitchi/features/settings/data/app_settings.dart';

/// Feature-local repository contract for persisted settings.
abstract interface class SettingsRepository {
  AppSettings read();

  Future<void> write(AppSettings settings);
}
