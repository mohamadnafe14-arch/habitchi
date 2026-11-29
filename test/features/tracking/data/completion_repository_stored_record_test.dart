import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_key.dart';
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_writer.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../helpers/completion_test_data.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/hive_test_helper.dart';

CompletionRepositoryImpl _repository(Box<HabitCompletion> box) {
  return CompletionRepositoryImpl(
    CompletionWriter(
      HabitCompletionBoxStore(CompletionBoxOpener())..useBoxForTesting(box),
      FakeHabitRepository([]),
      FakeTodayProvider(DateTime.utc(2026, 1, 5)),
    ),
  );
}

void main() {
  late Directory dir;
  late Box<HabitCompletion> box;
  late CompletionRepositoryImpl repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<HabitCompletion>(HiveBoxNames.habitCompletions);
    repository = _repository(box);
  });

  tearDown(() async => closeTestHive(dir));

  test('malformed record is rejected by every read API', () async {
    await box.put(
      completionKey('habit-1', completionTestDate),
      const HabitCompletion(
        id: '',
        habitId: 'habit-1',
        dateKey: completionTestDate,
        completedAtMillis: 1,
      ),
    );
    expect(
      completionFailureOf(await repository.readAll()),
      isA<ValidationFailure>(),
    );
    expect(
      completionFailureOf(await repository.readForDate(completionTestDate)),
      isA<ValidationFailure>(),
    );
  });

  test('mismatched storage key is rejected by every read API', () async {
    await box.put(
      completionKey('habit-1', completionTestDate),
      const HabitCompletion(
        id: 'completion-1',
        habitId: 'habit-2',
        dateKey: completionTestDate,
        completedAtMillis: 1,
      ),
    );
    expect(
      completionFailureOf(await repository.readAll()),
      isA<ValidationFailure>(),
    );
    expect(
      completionFailureOf(await repository.readForDate(completionTestDate)),
      isA<ValidationFailure>(),
    );
  });

  test('valid records are filtered by their local date key', () async {
    const first = HabitCompletion(
      id: 'one',
      habitId: 'habit-1',
      dateKey: completionTestDate,
      completedAtMillis: 1,
    );
    const second = HabitCompletion(
      id: 'two',
      habitId: 'habit-2',
      dateKey: '2026-01-06',
      completedAtMillis: 2,
    );
    await box.put(completionKey('habit-1', completionTestDate), first);
    await box.put(completionKey('habit-2', '2026-01-06'), second);
    expect(
      completionsValueOf(await repository.readForDate(completionTestDate)),
      <HabitCompletion>[first],
    );
    expect(completionsValueOf(await repository.readAll()), hasLength(2));
  });
}
