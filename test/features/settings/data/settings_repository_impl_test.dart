import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository_impl.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../helpers/hive_test_helper.dart';

void main() {
  late Directory dir;
  late SettingsRepositoryImpl repository;

  setUp(() async {
    dir = await initTestHive();
    final box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
    final initializer = HiveInitializer()..useBoxForTesting(box);
    repository = SettingsRepositoryImpl(initializer);
  });

  tearDown(() async => closeTestHive(dir));

  test('returns initial settings when nothing is stored', () {
    expect(repository.read(), AppSettings.initial);
  });

  test('persists updated settings', () async {
    final updated = AppSettings.initial.copyWith(
      onboardingComplete: true,
      themeModeIndex: 2,
    );
    await repository.write(updated);
    expect(repository.read().onboardingComplete, isTrue);
    expect(repository.read().themeModeIndex, 2);
  });
}
