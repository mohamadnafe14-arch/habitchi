import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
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

CompletionRepository _repository(Box<HabitCompletion> box) {
  final store = HabitCompletionBoxStore(CompletionBoxOpener())
    ..useBoxForTesting(box);
  return CompletionRepositoryImpl(
    CompletionWriter(
      store,
      FakeHabitRepository([validHabit(id: 'habit-1')]),
      FakeTodayProvider(DateTime.utc(2026, 1, 5)),
    ),
  );
}

void main() {
  late Directory dir;

  setUp(() async => dir = await initTestHive());

  tearDown(() async => closeTestHive(dir));

  test('completion records survive Hive and repository reopening', () async {
    final initialBox = await Hive.openBox<HabitCompletion>(
      HiveBoxNames.habitCompletions,
    );
    final created = completionValueOf(
      await _repository(initialBox).complete('habit-1', completionTestDate),
    );

    await Hive.close();
    Hive.init(dir.path);
    final reopenedBox = await Hive.openBox<HabitCompletion>(
      HiveBoxNames.habitCompletions,
    );
    final restored = completionsValueOf(
      await _repository(reopenedBox).readAll(),
    );

    expect(restored, <HabitCompletion>[created]);
  });
}
