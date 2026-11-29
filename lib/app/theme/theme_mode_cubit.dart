import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/app/theme/theme_mode_state.dart';
import 'package:habitchi/app/theme/theme_mode_x.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:injectable/injectable.dart';

/// ViewModel for the user's theme preference.
@injectable
class ThemeModeCubit extends Cubit<ThemeModeState> {
  ThemeModeCubit(this._settings)
    : super(
        const ThemeModeState(AppThemeMode.system, status: ThemeStatus.loading),
      );

  final SettingsRepository _settings;

  Future<void> initialize() async {
    try {
      final result = await _settings.read();
      result.fold(
        (failure) => emit(
          ThemeModeState(
            AppThemeMode.system,
            status: ThemeStatus.failure,
            errorMessage: failure.message,
          ),
        ),
        (settings) =>
            emit(ThemeModeState(themeModeFromIndex(settings.themeModeIndex))),
      );
    } catch (error) {
      emit(
        ThemeModeState(
          AppThemeMode.system,
          status: ThemeStatus.failure,
          errorMessage: UnexpectedFailure(
            'The theme could not be loaded.',
            cause: error,
          ).message,
        ),
      );
    }
  }

  Future<void> setMode(AppThemeMode mode) async {
    if (state.status == ThemeStatus.saving) return;
    emit(state.copyWith(status: ThemeStatus.saving, clearError: true));
    try {
      final currentResult = await _settings.read();
      final current = currentResult.fold<AppSettings?>((failure) {
        emit(
          state.copyWith(
            mode: mode,
            status: ThemeStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return null;
      }, (settings) => settings);
      if (current == null) return;

      final result = await _settings.write(
        current.copyWith(themeModeIndex: mode.indexValue),
      );
      result.fold(
        (left) => emit(
          state.copyWith(
            mode: mode,
            status: ThemeStatus.failure,
            errorMessage: left.message,
          ),
        ),
        (_) => emit(ThemeModeState(mode)),
      );
    } catch (error) {
      emit(
        state.copyWith(
          mode: mode,
          status: ThemeStatus.failure,
          errorMessage: UnexpectedFailure(
            'The theme could not be updated.',
            cause: error,
          ).message,
        ),
      );
    }
  }
}
