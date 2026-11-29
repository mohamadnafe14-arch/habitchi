import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/app/theme/theme_mode_state.dart';
import 'package:habitchi/app/theme/widgets/theme_selector.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_test_harness.dart';
import '../../helpers/hive_test_helper.dart';

void main() {
  late Directory dir;
  late Box<AppSettings> box;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
    await box.put(
      HiveBoxNames.settings,
      AppSettings.initial.copyWith(onboardingComplete: true),
    );
    await configureTestApp(box);
  });

  tearDown(() async {
    await getIt.reset();
    await closeTestHive(dir);
  });

  testWidgets('theme selection persists across an app restart', (tester) async {
    await tester.pumpWidget(const HabitchiApp());
    await settleSplash(tester);
    expect(find.text('Dark'), findsOneWidget);

    final cubit = tester
        .element(find.byType(ThemeSelector))
        .read<ThemeModeCubit>();
    await tester.runAsync(() => cubit.setMode(AppThemeMode.dark));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    final stored = await getIt<SettingsRepository>().read();
    expect(stored.fold((_) => -1, (settings) => settings.themeModeIndex), 2);

    await tester.pumpWidget(const SizedBox.shrink());
    await configureTestApp(box);
    await tester.pumpWidget(const HabitchiApp());
    await settleSplash(tester);

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(find.text('Dark'), findsOneWidget);
  });
}
