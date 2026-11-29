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

void main() {
  late Directory dir;
  late Box<HabitCompletion> box;
  late FakeTodayProvider today;
  late CompletionRepository repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<HabitCompletion>(HiveBoxNames.habitCompletions);
    today = FakeTodayProvider(DateTime.utc(2026, 1, 4, 23, 59));
    final store = HabitCompletionBoxStore(CompletionBoxOpener())
      ..useBoxForTesting(box);
    repository = CompletionRepositoryImpl(
      CompletionWriter(
        store,
        FakeHabitRepository([validHabit(id: 'habit-1')]),
        today,
      ),
    );
  });

  tearDown(() async => closeTestHive(dir));

  test(
    'keeps the supplied local date when the UTC audit day differs',
    () async {
      final created = completionValueOf(
        await repository.complete('habit-1', completionTestDate),
      );
      final auditDay = DateTime.fromMillisecondsSinceEpoch(
        created.completedAtMillis,
        isUtc: true,
      );

      expect(auditDay.day, 4);
      expect(created.dateKey, completionTestDate);
      expect(created.completedAtMillis, today.now().millisecondsSinceEpoch);
      expect(
        completionsValueOf(await repository.readForDate(completionTestDate))
            .single
            .dateKey,
        completionTestDate,
      );
    },
  );
}
