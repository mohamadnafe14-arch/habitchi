import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/app/theme/theme_mode_state.dart';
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

  blocTest<ThemeModeCubit, ThemeModeState>(
    'starts from the persisted system preference',
    build: () => ThemeModeCubit(settings),
    expect: () => <ThemeModeState>[],
  );

  blocTest<ThemeModeCubit, ThemeModeState>(
    'emits and persists the selected theme',
    build: () => ThemeModeCubit(settings),
    act: (cubit) => cubit.setMode(AppThemeMode.dark),
    expect: () => [ThemeModeState(AppThemeMode.dark)],
    verify: (_) => verify(() => settings.write(any())).called(1),
  );
}
