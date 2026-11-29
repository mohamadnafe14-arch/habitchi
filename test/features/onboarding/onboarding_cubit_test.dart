import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_cubit.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_state.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository settings;

  setUp(() {
    settings = MockSettingsRepository();
    registerFallbackValue(AppSettings.initial);
    when(() => settings.read()).thenReturn(AppSettings.initial);
    when(() => settings.write(any())).thenAnswer((_) async {});
  });

  blocTest<OnboardingCubit, OnboardingState>(
    'changes the active slide',
    build: () => OnboardingCubit(settings),
    act: (cubit) => cubit.setPage(1),
    expect: () => [const OnboardingState(pageIndex: 1)],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    'persists completion and emits the completed state',
    build: () => OnboardingCubit(settings),
    act: (cubit) => cubit.complete(),
    expect: () => [const OnboardingState(completed: true)],
    verify: (_) => verify(() => settings.write(any())).called(1),
  );
}
