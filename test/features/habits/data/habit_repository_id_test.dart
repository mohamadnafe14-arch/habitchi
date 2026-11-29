import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_box_store.dart';
import 'package:habitchi/features/habits/data/habit_repository_impl.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../helpers/habit_test_data.dart';
import '../../../helpers/hive_test_helper.dart';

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

  test('readAll rejects a habit with a missing id', () async {
    await box.put('', validHabit(id: ''));

    expect(
      habitFailureOf(await repository.readAll()),
      isA<ValidationFailure>(),
    );
  });

  test('readAll rejects a key/id mismatch', () async {
    await box.put('stored-key', validHabit(id: 'different-id'));

    final failure = habitFailureOf(await repository.readAll());

    expect(failure?.message, 'Habit id does not match its storage key.');
  });

  test('read rejects a key/id mismatch', () async {
    await box.put('stored-key', validHabit(id: 'different-id'));

    final failure = habitFailureOf(await repository.read('stored-key'));

    expect(failure?.message, 'Habit id does not match its storage key.');
  });

  test('update cannot duplicate a mismatched record', () async {
    await box.put('stored-key', validHabit(id: 'different-id'));

    final failure = habitFailureOf(
      await repository.update('stored-key', validHabitInput()),
    );

    expect(failure, isNotNull);
    expect(box.get('stored-key')?.id, 'different-id');
    expect(box.get('different-id'), isNull);
  });
}
