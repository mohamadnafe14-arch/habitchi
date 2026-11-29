import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit_failure.dart';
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
import '../../../helpers/hive_test_helper.dart';

void main() {
  late Directory dir;
  late Box<HabitCompletion> box;
  late CompletionRepository repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<HabitCompletion>(HiveBoxNames.habitCompletions);
    final store = HabitCompletionBoxStore(CompletionBoxOpener())
      ..useBoxForTesting(box);
    repository = CompletionRepositoryImpl(
      CompletionWriter(
        store,
        FakeHabitRepository([]),
        FakeTodayProvider(DateTime.utc(2026, 1, 5)),
      ),
    );
  });

  tearDown(() async => closeTestHive(dir));

  test('rejects a blank habit id', () async {
    final failure = completionFailureOf(
      await repository.complete(' ', completionTestDate),
    );
    expect(failure, isA<ValidationFailure>());
  });

  test('rejects malformed and impossible date keys', () async {
    for (final dateKey in <String>['2026-1-05', '2026-02-30']) {
      final completeFailure = completionFailureOf(
        await repository.complete('habit-1', dateKey),
      );
      expect(completeFailure, isA<ValidationFailure>(), reason: dateKey);
      final readFailure = completionFailureOf(
        await repository.readForDate(dateKey),
      );
      expect(readFailure, isA<ValidationFailure>(), reason: dateKey);
    }
  });

  test('rejects completion for a missing habit', () async {
    final failure = completionFailureOf(
      await repository.complete('missing', completionTestDate),
    );
    expect(failure, isA<HabitNotFoundFailure>());
    expect(box.isEmpty, isTrue);
  });

  test('rejects a stored completion whose key does not match', () async {
    await box.put(
      completionKey('habit-1', completionTestDate),
      const HabitCompletion(
        id: 'completion-1',
        habitId: 'habit-2',
        dateKey: completionTestDate,
        completedAtMillis: 1,
      ),
    );

    final failure = completionFailureOf(await repository.readAll());
    expect(failure, isA<ValidationFailure>());
  });

  test('rejects a stored completion with a missing id', () async {
    await box.put(
      completionKey('habit-1', completionTestDate),
      const HabitCompletion(
        id: '',
        habitId: 'habit-1',
        dateKey: completionTestDate,
        completedAtMillis: 1,
      ),
    );

    final failure = completionFailureOf(await repository.readAll());
    expect(failure, isA<ValidationFailure>());
  });
}
