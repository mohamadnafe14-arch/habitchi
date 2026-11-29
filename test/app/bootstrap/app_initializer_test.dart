import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/core/constants/type_ids.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../helpers/hive_test_helper.dart';

class _StubHiveInitializer extends HiveInitializer {
  _StubHiveInitializer(this.result);

  Result<void> result;
  int calls = 0;

  @override
  Future<Result<void>> initFlutter() async {
    calls++;
    return result;
  }
}

void _expectGeneratedAdaptersRegistered() {
  expect(Hive.isAdapterRegistered(TypeIds.appSettings), isTrue);
  expect(Hive.isAdapterRegistered(TypeIds.habit), isTrue);
  expect(Hive.isAdapterRegistered(TypeIds.habitCompletion), isTrue);
}

void main() {
  late Directory dir;

  setUp(() async => dir = await initTestHive(registerAdapters: false));
  tearDown(() async => closeTestHive(dir));

  test('runs Hive initialization only once on success', () async {
    final hive = _StubHiveInitializer(const Right<Failure, void>(null));
    final initializer = AppInitializer(hive);

    expect((await initializer.init()).isRight(), isTrue);
    _expectGeneratedAdaptersRegistered();
    expect((await initializer.init()).isRight(), isTrue);
    expect(hive.calls, 1);
  });

  test('maps initialization failures and allows retry', () async {
    final hive = _StubHiveInitializer(
      Left<Failure, void>(
        const StorageFailure(
          'Local storage could not be initialized.',
          operation: 'initFlutter',
        ),
      ),
    );
    final initializer = AppInitializer(hive);

    final first = await initializer.init();
    expect(
      first.fold((failure) => failure, (_) => null),
      isA<StorageFailure>(),
    );

    hive.result = const Right<Failure, void>(null);
    expect((await initializer.init()).isRight(), isTrue);
    _expectGeneratedAdaptersRegistered();
    expect(hive.calls, 2);
  });
}
