import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/app/theme/theme_mode_state.dart';
import 'package:habitchi/app/theme/theme_mode_x.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:injectable/injectable.dart';

/// ViewModel for the user's theme preference.
@injectable
class ThemeModeCubit extends Cubit<ThemeModeState> {
  ThemeModeCubit(this._settings)
    : super(
        ThemeModeState(themeModeFromIndex(_settings.read().themeModeIndex)),
      );

  final SettingsRepository _settings;

  Future<void> setMode(AppThemeMode mode) async {
    final current = _settings.read();
    await _settings.write(current.copyWith(themeModeIndex: mode.indexValue));
    emit(ThemeModeState(mode));
  }
}
