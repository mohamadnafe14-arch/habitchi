import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/splash/presentation/splash_cubit.dart';
import 'package:habitchi/features/splash/presentation/splash_state.dart';
import 'package:mocktail/mocktail.dart';

class MockAppInitializer extends Mock implements AppInitializer {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockAppInitializer initializer;
  late MockSettingsRepository settings;

  setUp(() {
    initializer = MockAppInitializer();
    settings = MockSettingsRepository();
    when(() => initializer.init())
        .thenAnswer((_) async => const Right<Failure, void>(null));
    when(
      () => settings.read(),
    ).thenAnswer((_) async => Right<Failure, AppSettings>(AppSettings.initial));
  });

  test('reports onboarding state after successful startup', () async {
    final cubit = SplashCubit(initializer, settings);

    final states = <SplashState>[];
    cubit.stream.listen(states.add);
    await cubit.initialize();
    await Future<void>.delayed(minimumSplashDuration);

    expect(states, [
      const SplashState(status: SplashStatus.loading),
      const SplashState(status: SplashStatus.ready),
    ]);
    verify(() => initializer.init()).called(1);
  });

  test('exposes a failure state when startup fails', () async {
    when(() => initializer.init()).thenAnswer(
      (_) async => Left<Failure, void>(
        const StorageFailure('Local storage could not be initialized.'),
      ),
    );
    final cubit = SplashCubit(initializer, settings);

    await cubit.initialize();

    expect(cubit.state.status, SplashStatus.failure);
    expect(cubit.state.errorMessage, 'Local storage could not be initialized.');
    expect(cubit.state.onboardingComplete, isFalse);
  });

  test('exposes a failure state when settings cannot be read', () async {
    when(() => settings.read()).thenAnswer(
      (_) async => Left<Failure, AppSettings>(
        const StorageFailure('Settings could not be read.'),
      ),
    );
    final cubit = SplashCubit(initializer, settings);

    await cubit.initialize();

    expect(cubit.state.status, SplashStatus.failure);
    expect(cubit.state.errorMessage, 'Settings could not be read.');
  });
}
