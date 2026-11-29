import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_box_store.dart';
import 'package:habitchi/features/habits/data/habit_failure.dart';
import 'package:habitchi/features/habits/data/habit_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_writer.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../helpers/completion_test_data.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';
import '../../../helpers/hive_test_helper.dart';

void main() {
  late Directory dir;
  late HabitRepositoryImpl habits;
  late CompletionRepository completions;

  setUp(() async {
    dir = await initTestHive();
    final habitBox = await Hive.openBox<Habit>(HiveBoxNames.habits);
    final completionBox = await Hive.openBox<HabitCompletion>(
      HiveBoxNames.habitCompletions,
    );
    habits = HabitRepositoryImpl(HabitBoxStore())..useBoxForTesting(habitBox);
    final store = HabitCompletionBoxStore(CompletionBoxOpener())
      ..useBoxForTesting(completionBox);
    completions = CompletionRepositoryImpl(
      CompletionWriter(
        store,
        habits,
        FakeTodayProvider(DateTime.utc(2026, 1, 5)),
      ),
    );
  });

  tearDown(() async => closeTestHive(dir));

  test('deleting a habit retains its completion records', () async {
    final habit = habitValueOf(await habits.create(validHabitInput()));
    final completion = completionValueOf(
      await completions.complete(habit.id, completionTestDate),
    );

    await habits.delete(habit.id);

    expect(
      completionFailureOf(await habits.read(habit.id)),
      isA<HabitNotFoundFailure>(),
    );
    expect(completionsValueOf(await completions.readAll()), <dynamic>[
      completion,
    ]);
    final blocked = completionFailureOf(
      await completions.complete(habit.id, '2026-01-06'),
    );
    expect(blocked, isA<HabitNotFoundFailure>());
    expect(completionsValueOf(await completions.readAll()), hasLength(1));
  });

  test(
    'repeating a retained completion after deletion is idempotent',
    () async {
      final habit = habitValueOf(await habits.create(validHabitInput()));
      final completion = completionValueOf(
        await completions.complete(habit.id, completionTestDate),
      );

      await habits.delete(habit.id);
      final repeated = completionValueOf(
        await completions.complete(habit.id, completionTestDate),
      );

      expect(repeated, completion);
      expect(completionsValueOf(await completions.readAll()), hasLength(1));
    },
  );
}
