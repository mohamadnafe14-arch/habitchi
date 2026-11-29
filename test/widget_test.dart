import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/settings/data/settings_repository_impl.dart';
import 'package:habitchi/features/splash/presentation/splash_cubit.dart';
import 'package:hive_ce/hive_ce.dart';

import 'helpers/hive_test_helper.dart';

class _FakeAppInitializer implements AppInitializer {
  @override
  Future<Result<void>> init() async => const Right<Failure, void>(null);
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
    await getIt.unregister<AppInitializer>();
    getIt.registerSingleton<AppInitializer>(_FakeAppInitializer());
  });

  tearDown(() async {
    await getIt.reset();
    await closeTestHive(dir);
  });

  testWidgets('boots first launch into onboarding', (tester) async {
    await tester.pumpWidget(const HabitchiApp());
    await tester.pump();

    expect(find.text('HABITCHI'), findsOneWidget);
    await tester.pump(
      minimumSplashDuration + const Duration(milliseconds: 100),
    );
    await tester.pumpAndSettle();

    expect(find.text('Build habits'), findsOneWidget);
    expect(find.text('HABITCHI'), findsNothing);
  });
}
