import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:hive_ce/hive_ce.dart';

import 'helpers/hive_test_helper.dart';

class _FakeAppInitializer implements AppInitializer {
  @override
  Future<void> init() async {}
}

void main() {
  late Directory dir;

  setUp(() async {
    await getIt.reset();
    configureDependencies();
    dir = await initTestHive();
    final box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
    getIt<HiveInitializer>().useBoxForTesting(box);
    await getIt.unregister<AppInitializer>();
    getIt.registerSingleton<AppInitializer>(_FakeAppInitializer());
  });

  tearDown(() async {
    await getIt.reset();
    await closeTestHive(dir);
  });

  testWidgets('boots into the animated splash', (tester) async {
    await tester.pumpWidget(const HabitchiApp());

    expect(find.text('HABITCHI'), findsOneWidget);
    expect(find.text('Build habits. Evolve yourself.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });
}
