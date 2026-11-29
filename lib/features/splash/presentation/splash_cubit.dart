import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/splash/presentation/splash_state.dart';
import 'package:injectable/injectable.dart';

const Duration minimumSplashDuration = Duration(milliseconds: 800);

/// ViewModel that completes startup work before the animated splash exits.
@injectable
class SplashCubit extends Cubit<SplashState> {
  SplashCubit(this._initializer, this._settings) : super(const SplashState());

  final AppInitializer _initializer;
  final SettingsRepository _settings;
  bool _running = false;

  Future<void> initialize() async {
    if (_running || state.status == SplashStatus.ready) return;
    _running = true;
    emit(const SplashState(status: SplashStatus.loading));
    try {
      final startup = await _initializer.init();
      final failure = startup.fold<Failure?>((left) => left, (_) => null);
      if (failure != null) {
        emit(
          SplashState(
            status: SplashStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      }

      await Future<void>.delayed(minimumSplashDuration);
      final settingsResult = await _settings.read();
      settingsResult.fold(
        (left) => emit(
          SplashState(status: SplashStatus.failure, errorMessage: left.message),
        ),
        (settings) => emit(
          SplashState(
            status: SplashStatus.ready,
            onboardingComplete: settings.onboardingComplete,
          ),
        ),
      );
    } catch (error) {
      emit(
        SplashState(
          status: SplashStatus.failure,
          errorMessage: UnexpectedFailure(
            'Startup failed unexpectedly.',
            cause: error,
          ).message,
        ),
      );
    } finally {
      _running = false;
    }
  }
}
