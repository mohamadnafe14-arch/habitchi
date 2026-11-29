import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/app/theme/theme_mode_state.dart';
import 'package:habitchi/app/theme/widgets/theme_selector.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_app.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository settings;
  late ThemeModeCubit cubit;

  setUp(() async {
    settings = MockSettingsRepository();
    registerFallbackValue(AppSettings.initial);
    when(
      () => settings.read(),
    ).thenAnswer((_) async => Right<Failure, AppSettings>(AppSettings.initial));
    when(() => settings.write(any()))
        .thenAnswer((_) async => const Right<Failure, void>(null));
    cubit = ThemeModeCubit(settings);
    await cubit.initialize();
  });

  Future<void> pumpSelector(WidgetTester tester) {
    return pumpTestApp(
      tester,
      BlocProvider<ThemeModeCubit>.value(
        value: cubit,
        child: const ThemeSelector(),
      ),
    );
  }

  testWidgets('selects and persists a theme', (tester) async {
    await pumpSelector(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(cubit.state.mode, AppThemeMode.dark);
    verify(
      () => settings.write(
        captureAny<AppSettings>(
          that: predicate((AppSettings value) => value.themeModeIndex == 2),
        ),
      ),
    ).called(1);
  });

  testWidgets('offers retry after a persistence failure', (tester) async {
    when(() => settings.write(any())).thenAnswer(
      (_) async => Left<Failure, void>(
        const StorageFailure('Settings could not be saved.'),
      ),
    );
    await pumpSelector(tester);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(find.text('Settings could not be saved.'), findsOneWidget);
    expect(cubit.state.status, ThemeStatus.failure);

    when(() => settings.write(any()))
        .thenAnswer((_) async => const Right<Failure, void>(null));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Settings could not be saved.'), findsNothing);
    expect(cubit.state.mode, AppThemeMode.light);
  });
}
