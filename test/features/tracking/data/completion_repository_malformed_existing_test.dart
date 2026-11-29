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

void main() {
  late Directory dir;
  late Box<HabitCompletion> box;
  late CompletionRepositoryImpl repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<HabitCompletion>(HiveBoxNames.habitCompletions);
    repository = CompletionRepositoryImpl(
      CompletionWriter(
        HabitCompletionBoxStore(CompletionBoxOpener())..useBoxForTesting(box),
        FakeHabitRepository([]),
        FakeTodayProvider(DateTime.utc(2026, 1, 5)),
      ),
    );
  });

  tearDown(() async => closeTestHive(dir));

  test(
    'complete rejects a malformed existing record without overwriting',
    () async {
      const stored = HabitCompletion(
        id: '',
        habitId: 'habit-1',
        dateKey: completionTestDate,
        completedAtMillis: 1,
      );
      await box.put(completionKey('habit-1', completionTestDate), stored);

      final failure = completionFailureOf(
        await repository.complete('habit-1', completionTestDate),
      );

      expect(failure, isA<ValidationFailure>());
      expect(box.get(completionKey('habit-1', completionTestDate)), stored);
    },
  );
}
