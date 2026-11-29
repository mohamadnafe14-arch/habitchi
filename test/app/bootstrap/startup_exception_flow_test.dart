import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/app/bootstrap/app_startup.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../helpers/app_test_harness.dart';
import '../../helpers/hive_test_helper.dart';

class _ThrowingThenSuccessInitializer implements AppInitializer {
  int callCount = 0;

  @override
  Future<Result<void>> init() async {
    callCount++;
    if (callCount == 1) throw StateError('storage engine unavailable');
    return const Right<Failure, void>(null);
  }
}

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

  testWidgets('unexpected startup exception is retryable and recovers', (
    tester,
  ) async {
    const message = 'The app could not start.';
    final initializer = _ThrowingThenSuccessInitializer();
    Widget? launched;

    await startApplication(initializer, (app) => launched = app);
    await tester.pumpWidget(launched!);
    await tester.pumpAndSettle();

    expect(find.text('Unable to start Habitchi'), findsOneWidget);
    expect(find.text(message), findsOneWidget);
    expect(find.text('HABITCHI'), findsNothing);
    expect(initializer.callCount, 1);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(initializer.callCount, 2);
    expect(launched, isA<HabitchiApp>());

    await tester.pumpWidget(launched!);
    await settleSplash(tester);

    expect(find.byType(HabitchiApp), findsOneWidget);
    expect(find.text('Unable to start Habitchi'), findsNothing);
    expect(find.text('Build habits'), findsOneWidget);
  });
}
