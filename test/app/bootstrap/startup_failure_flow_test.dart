import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/bootstrap/app_startup.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/result/result.dart';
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
    await configureTestApp(box);
  });

  tearDown(() async {
    await getIt.reset();
    await closeTestHive(dir);
  });

  testWidgets('startup failure is shown instead of a broken app', (
    tester,
  ) async {
    const message = 'Local storage could not be initialized.';
    final initializer = SequenceAppInitializer(<Result<void>>[
      Left<Failure, void>(StorageFailure(message)),
      const Right<Failure, void>(null),
    ]);
    Widget? launched;

    await startApplication(initializer, (app) => launched = app);
    await tester.pumpWidget(launched!);
    await tester.pumpAndSettle();

    expect(find.text('Unable to start Habitchi'), findsOneWidget);
    expect(find.text(message), findsOneWidget);
    expect(find.text('HABITCHI'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(launched!);
    await settleSplash(tester);

    expect(find.text('Build habits'), findsOneWidget);
  });
}
