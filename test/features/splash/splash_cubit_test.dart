import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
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
    when(() => initializer.init()).thenAnswer((_) async {});
    when(() => settings.read()).thenReturn(AppSettings.initial);
  });

  blocTest<SplashCubit, SplashState>(
    'initializes the app then reports onboarding state',
    build: () => SplashCubit(initializer, settings),
    act: (cubit) => cubit.initialize(),
    wait: const Duration(milliseconds: 850),
    expect: () => [const SplashState(ready: true)],
    verify: (_) => verify(() => initializer.init()).called(1),
  );
}
