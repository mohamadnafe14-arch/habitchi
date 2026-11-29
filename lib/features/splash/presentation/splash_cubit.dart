import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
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

  Future<void> initialize() async {
    await Future.wait(<Future<void>>[
      _initializer.init(),
      Future<void>.delayed(minimumSplashDuration),
    ]);
    final done = _settings.read().onboardingComplete;
    emit(SplashState(ready: true, onboardingComplete: done));
  }
}
