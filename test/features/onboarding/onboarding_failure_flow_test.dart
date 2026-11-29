import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../helpers/app_test_harness.dart';
import '../../helpers/hive_test_helper.dart';

void main() {
  late Directory dir;
  late Box<AppSettings> box;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
  });

  tearDown(() async {
    await getIt.reset();
    await closeTestHive(dir);
  });

  testWidgets('onboarding persistence failure is visible and retryable', (
    tester,
  ) async {
    final repository = FailingOnceSettingsRepository();
    await configureTestApp(box, repository: repository);
    await tester.pumpWidget(const HabitchiApp());
    await settleSplash(tester);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Settings could not be saved.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Welcome to Habitchi'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Habitchi'), findsOneWidget);
    expect(find.text('Settings could not be saved.'), findsNothing);
    final result = await repository.read();
    expect(
      result.fold((_) => false, (settings) => settings.onboardingComplete),
      isTrue,
    );
  });
}
