import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_key.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_writer.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../helpers/completion_test_data.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';
import '../../../helpers/hive_test_helper.dart';

void main() {
  late Directory dir;
  late Box<HabitCompletion> box;
  late FakeHabitRepository habits;
  late FakeTodayProvider today;
  late CompletionRepository repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<HabitCompletion>(HiveBoxNames.habitCompletions);
    habits = FakeHabitRepository([
      validHabit(id: 'habit-1'),
      validHabit(id: 'habit-2', name: 'Write'),
    ]);
    today = FakeTodayProvider(DateTime.utc(2026, 1, 5, 12, 30));
    final store = HabitCompletionBoxStore(CompletionBoxOpener())
      ..useBoxForTesting(box);
    repository = CompletionRepositoryImpl(
      CompletionWriter(store, habits, today),
    );
  });

  tearDown(() async => closeTestHive(dir));

  test('complete stores and reads one completion', () async {
    final created = completionValueOf(
      await repository.complete('habit-1', completionTestDate),
    );

    expect(created.habitId, 'habit-1');
    expect(created.dateKey, completionTestDate);
    expect(created.completedAtMillis, today.now().millisecondsSinceEpoch);
    expect(box.keys, contains(completionKey('habit-1', completionTestDate)));
    expect(completionsValueOf(await repository.readAll()), <dynamic>[created]);
  });

  test('repeated completion returns the same persisted record', () async {
    final first = completionValueOf(
      await repository.complete('habit-1', completionTestDate),
    );
    final second = completionValueOf(
      await repository.complete('habit-1', completionTestDate),
    );

    expect(second, first);
    expect(box.length, 1);
  });

  test('stores multiple habits and dates under distinct keys', () async {
    await repository.complete('habit-1', completionTestDate);
    await repository.complete('habit-2', completionTestDate);
    await repository.complete('habit-1', '2026-01-06');

    expect(box.length, 3);
    expect(
      completionsValueOf(await repository.readForDate(completionTestDate)),
      hasLength(2),
    );
    final nextDay = completionsValueOf(
      await repository.readForDate('2026-01-06'),
    );
    expect(nextDay.single.habitId, 'habit-1');
  });

  test('undo removes a completion and a repeat undo succeeds', () async {
    await repository.complete('habit-1', completionTestDate);

    expect(
      completionFailureOf(await repository.undo('habit-1', completionTestDate)),
      isNull,
    );
    expect(completionsValueOf(await repository.readAll()), isEmpty);
    expect(
      completionFailureOf(await repository.undo('habit-1', completionTestDate)),
      isNull,
    );
  });
}
