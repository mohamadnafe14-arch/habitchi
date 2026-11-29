import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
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

  test('create stores a valid habit with a generated UUID', () async {
    final created = habitValueOf(await repository.create(validHabitInput()));

    expect(created.id, isNot('Read'));
    expect(created.id.length, 36);
    expect(habitValueOf(await repository.read(created.id)), created);
  });

  test('create assigns distinct ids to identical habits', () async {
    final first = habitValueOf(await repository.create(validHabitInput()));
    final second = habitValueOf(await repository.create(validHabitInput()));

    expect(first.id, isNot(second.id));
  });

  test('readAll returns habits sorted by name', () async {
    await repository.create(validHabitInput(name: 'Zed'));
    await repository.create(validHabitInput(name: 'Alpha'));

    final habits = habitValueOf(await repository.readAll());

    expect(habits.map((habit) => habit.name), ['Alpha', 'Zed']);
  });

  test('update preserves the original id while replacing fields', () async {
    final created = habitValueOf(await repository.create(validHabitInput()));

    final updated = habitValueOf(
      await repository.update(
        created.id,
        validHabitInput(name: 'Study', weekdays: const <int>{2, 4}),
      ),
    );

    expect(updated.id, created.id);
    expect(updated.name, 'Study');
    expect(updated.weekdays, <int>[2, 4]);
    expect(habitValueOf(await repository.read(created.id)), updated);
  });

  test('delete removes an existing habit', () async {
    final created = habitValueOf(await repository.create(validHabitInput()));

    expect(habitFailureOf(await repository.delete(created.id)), isNull);
    expect(habitFailureOf(await repository.read(created.id)), isNotNull);
  });
}
