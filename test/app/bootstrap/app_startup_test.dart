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
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/settings/data/settings_repository_impl.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../helpers/hive_test_helper.dart';

class _SequenceInitializer implements AppInitializer {
  _SequenceInitializer(this.results);

  final List<Result<void>> results;
  int _call = 0;

  @override
  Future<Result<void>> init() async => results[_call++];
}

void main() {
  late Directory dir;

  setUp(() async {
    await getIt.reset();
    configureDependencies();
    dir = await initTestHive();
    final box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
    (getIt<SettingsRepository>() as SettingsRepositoryImpl).useBoxForTesting(
      box,
    );
  });

  tearDown(() async {
    await getIt.reset();
    await closeTestHive(dir);
  });

  testWidgets('shows a retryable error on startup failure', (tester) async {
    const message = 'Local storage could not be initialized.';
    final initializer = _SequenceInitializer(<Result<void>>[
      Left<Failure, void>(const StorageFailure(message)),
      const Right<Failure, void>(null),
    ]);

    Widget? launched;
    await startApplication(initializer, (app) => launched = app);
    await tester.pumpWidget(launched!);
    await tester.pumpAndSettle();

    expect(find.text('Unable to start Habitchi'), findsOneWidget);
    expect(find.text(message), findsOneWidget);
    expect(find.byType(HabitchiApp), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(launched, isA<HabitchiApp>());
    await tester.pumpWidget(launched!);
    await tester.pumpAndSettle();
    expect(find.byType(HabitchiApp), findsOneWidget);
    expect(find.text('Unable to start Habitchi'), findsNothing);
    expect(initializer._call, 2);
  });
}
