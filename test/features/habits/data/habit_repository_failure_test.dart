import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_box_store.dart';
import 'package:habitchi/features/habits/data/habit_failure.dart';
import 'package:habitchi/features/habits/data/habit_repository_impl.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/habit_test_data.dart';
import '../../../helpers/hive_test_helper.dart';

class _ThrowingBox extends Mock implements Box<Habit> {
  @override
  bool get isOpen => true;

  @override
  Future<void> put(dynamic key, Habit value) async {
    throw StateError('storage unavailable');
  }
}

void main() {
  late Directory dir;
  late Box<Habit> box;
  late HabitRepositoryImpl repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<Habit>(HiveBoxNames.habits);
    repository = HabitRepositoryImpl(HabitBoxStore())..useBoxForTesting(box);
  });

  tearDown(() async => closeTestHive(dir));

  test('readAll rejects invalid stored records', () async {
    await box.put('bad', validHabit(categoryKey: 'unknown'));

    expect(
      habitFailureOf(await repository.readAll()),
      isA<ValidationFailure>(),
    );
  });

  test('read maps a missing id to HabitNotFoundFailure', () async {
    expect(
      habitFailureOf(await repository.read('missing')),
      isA<HabitNotFoundFailure>(),
    );
  });

  test('update rejects invalid input without changing storage', () async {
    final created = habitValueOf(await repository.create(validHabitInput()));

    final failure = habitFailureOf(
      await repository.update(created.id, validHabitInput(weekdays: const {})),
    );

    expect(failure, isA<ValidationFailure>());
    expect(habitValueOf(await repository.read(created.id)), created);
  });

  test('delete maps a missing id to HabitNotFoundFailure', () async {
    expect(
      habitFailureOf(await repository.delete('missing')),
      isA<HabitNotFoundFailure>(),
    );
  });

  test('maps storage failures to Left StorageFailure', () async {
    repository.useBoxForTesting(_ThrowingBox() as Box<Habit>);

    final failure = habitFailureOf(await repository.create(validHabitInput()));

    expect(failure, isA<StorageFailure>());
    expect((failure! as StorageFailure).operation, 'write');
  });
}
