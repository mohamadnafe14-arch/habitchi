import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';

/// Feature-local repository contract for persisted settings.
abstract interface class SettingsRepository {
  Future<Result<AppSettings>> read();

  Future<Result<void>> write(AppSettings settings);
}
