import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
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
    when(
      () => settings.read(),
    ).thenAnswer((_) async => Right<Failure, AppSettings>(AppSettings.initial));
    when(() => settings.write(any()))
        .thenAnswer((_) async => const Right<Failure, void>(null));
  });

  test('changes the active slide and ignores out-of-range pages', () {
    final cubit = OnboardingCubit(settings);

    cubit.setPage(1);
    expect(cubit.state.pageIndex, 1);
    cubit.setPage(-1);
    cubit.setPage(99);
    expect(cubit.state.pageIndex, 1);
  });

  test('persists completion and emits the completed state', () async {
    final cubit = OnboardingCubit(settings);

    await cubit.complete();

    expect(cubit.state.completed, isTrue);
    verify(
      () => settings.write(
        captureAny<AppSettings>(
          that: predicate((AppSettings value) => value.onboardingComplete),
        ),
      ),
    ).called(1);
  });

  test('exposes a failure state when completion cannot be saved', () async {
    when(() => settings.write(any())).thenAnswer(
      (_) async => Left<Failure, void>(
        const StorageFailure('Settings could not be saved.'),
      ),
    );
    final cubit = OnboardingCubit(settings);

    await cubit.complete();

    expect(cubit.state.status, OnboardingStatus.failure);
    expect(cubit.state.errorMessage, 'Settings could not be saved.');
    expect(cubit.state.completed, isFalse);
  });
}
