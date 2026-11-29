import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_cubit.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_page.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:hive_ce/hive_ce.dart';

import 'helpers/app_test_harness.dart';
import 'helpers/hive_test_helper.dart';

void main() {
  late Directory dir;
  late Box<AppSettings> box;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
    await configureTestApp(box);
  });

  tearDown(() async {
    await getIt.reset();
    await closeTestHive(dir);
  });

  Future<void> pumpApp(WidgetTester tester) =>
      tester.pumpWidget(const HabitchiApp());

  testWidgets('first launch shows onboarding after the splash flow', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.pump();
    expect(find.text('HABITCHI'), findsOneWidget);

    await settleSplash(tester);

    expect(find.text('Build habits'), findsOneWidget);
    expect(find.text('HABITCHI'), findsNothing);
  });

  testWidgets('completing onboarding navigates home and persists', (
    tester,
  ) async {
    await pumpApp(tester);
    await settleSplash(tester);
    expect(find.text('Skip'), findsOneWidget);
    final cubit = tester
        .element(find.byType(OnboardingPage))
        .read<OnboardingCubit>();
    await tester.runAsync(cubit.complete);
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Habitchi'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    final result = await getIt<SettingsRepository>().read();
    expect(
      result.fold((_) => false, (settings) => settings.onboardingComplete),
      isTrue,
    );
  });

  testWidgets('returning users reach home without onboarding', (tester) async {
    await tester.runAsync(
      () => box.put(
        HiveBoxNames.settings,
        AppSettings.initial.copyWith(onboardingComplete: true),
      ),
    );

    await pumpApp(tester);
    await settleSplash(tester);

    expect(find.text('Welcome to Habitchi'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    expect(find.text('Build habits'), findsNothing);
  });
}
