import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/app/theme/theme_mode_state.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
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

  test('restores the persisted theme on initialization', () async {
    when(() => settings.read()).thenAnswer(
      (_) async => Right<Failure, AppSettings>(
        AppSettings.initial.copyWith(themeModeIndex: 2),
      ),
    );
    final cubit = ThemeModeCubit(settings);

    await cubit.initialize();

    expect(cubit.state.mode, AppThemeMode.dark);
    expect(cubit.state.status, ThemeStatus.ready);
  });

  test('catches unexpected errors while loading the theme', () async {
    when(() => settings.read())
        .thenAnswer((_) async => throw StateError('boom'));
    final cubit = ThemeModeCubit(settings);

    await cubit.initialize();

    expect(cubit.state.status, ThemeStatus.failure);
    expect(cubit.state.errorMessage, 'The theme could not be loaded.');
  });

  test('persists the selected theme mode', () async {
    final cubit = ThemeModeCubit(settings);
    await cubit.initialize();

    await cubit.setMode(AppThemeMode.light);

    expect(cubit.state.mode, AppThemeMode.light);
    verify(
      () => settings.write(
        captureAny<AppSettings>(
          that: predicate((AppSettings value) => value.themeModeIndex == 1),
        ),
      ),
    ).called(1);
  });

  test('exposes a failure state when persistence fails', () async {
    when(() => settings.write(any())).thenAnswer(
      (_) async => Left<Failure, void>(
        const StorageFailure('Settings could not be saved.'),
      ),
    );
    final cubit = ThemeModeCubit(settings);
    await cubit.initialize();

    await cubit.setMode(AppThemeMode.dark);

    expect(cubit.state.status, ThemeStatus.failure);
    expect(cubit.state.errorMessage, 'Settings could not be saved.');
    expect(cubit.state.mode, AppThemeMode.dark);
  });
}
