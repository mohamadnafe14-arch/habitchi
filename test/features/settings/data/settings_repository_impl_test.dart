import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository_impl.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/hive_test_helper.dart';

class _ThrowingBox extends Mock implements Box<AppSettings> {
  @override
  bool get isOpen => true;

  @override
  AppSettings? get(dynamic key, {AppSettings? defaultValue}) =>
      AppSettings.initial;

  @override
  Future<void> put(dynamic key, AppSettings value) async {
    throw StateError('storage unavailable');
  }
}

Failure? failureOf(Result<dynamic> result) =>
    result.fold((failure) => failure, (_) => null);

AppSettings settingsOf(Result<AppSettings> result) =>
    result.fold((failure) => fail(failure.message), (settings) => settings);

void main() {
  late Directory dir;
  late Box<AppSettings> box;
  late SettingsRepositoryImpl repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
    repository = SettingsRepositoryImpl()..useBoxForTesting(box);
  });

  tearDown(() async => closeTestHive(dir));

  test('returns Right with initial settings for an empty box', () async {
    final result = await repository.read();

    expect(result.isRight(), isTrue);
    expect(settingsOf(result).onboardingComplete, isFalse);
  });

  test('persists updated settings as Right', () async {
    final updated = AppSettings.initial.copyWith(
      onboardingComplete: true,
      themeModeIndex: 2,
    );

    expect(failureOf(await repository.write(updated)), isNull);
    final result = await repository.read();
    final stored = result.fold((_) => null, (settings) => settings)!;
    expect(stored.onboardingComplete, isTrue);
    expect(stored.themeModeIndex, 2);
  });

  test('maps invalid stored data to a Left ValidationFailure', () async {
    await box.put(
      HiveBoxNames.settings,
      AppSettings.initial.copyWith(themeModeIndex: 9),
    );

    expect(failureOf(await repository.read()), isA<ValidationFailure>());
  });

  test('maps storage errors to a Left StorageFailure', () async {
    repository.useBoxForTesting(_ThrowingBox() as Box<AppSettings>);

    final failure = failureOf(
      await repository.write(AppSettings.initial.copyWith(themeModeIndex: 1)),
    );

    expect(failure, isA<StorageFailure>());
    expect((failure! as StorageFailure).operation, 'write');
  });
}
