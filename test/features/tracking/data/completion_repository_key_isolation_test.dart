import 'dart:async';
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

import '../../../helpers/completion_storage_fakes.dart';
import '../../../helpers/completion_test_data.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';
import '../../../helpers/hive_test_helper.dart';

CompletionRepository _repository(HabitCompletionBoxStore store) {
  return CompletionRepositoryImpl(
    CompletionWriter(
      store,
      FakeHabitRepository([
        validHabit(id: 'habit-1'),
        validHabit(id: 'habit-2'),
      ]),
      FakeTodayProvider(DateTime.utc(2026, 1, 4, 23, 59)),
    ),
  );
}

void main() {
  late Directory dir;
  late Box<HabitCompletion> box;
  late GatedCompletionStore store;
  late CompletionRepository repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<HabitCompletion>(HiveBoxNames.habitCompletions);
    store = GatedCompletionStore(
      HabitCompletionBoxStore(CompletionBoxOpener())..useBoxForTesting(box),
    );
    repository = _repository(store);
  });

  tearDown(() async => closeTestHive(dir));

  test('different keys progress independently', () async {
    final gate = Completer<void>();
    addTearDown(() {
      if (!gate.isCompleted) gate.complete();
    });
    final firstKey = completionKey('habit-1', completionTestDate);
    store
      ..gatePutFor = firstKey
      ..putGate = gate.future;
    final first = repository.complete('habit-1', completionTestDate);
    await store.putStarted.future;
    final second = repository.complete('habit-2', completionTestDate);

    final secondResult = await second;
    expect(
      secondResult.isRight(),
      isTrue,
      reason: 'A different key must finish while the first write is gated.',
    );

    gate.complete();
    final firstResult = await first;
    expect(firstResult.isRight(), isTrue);
    expect(completionValueOf(firstResult).habitId, 'habit-1');
    expect(completionValueOf(secondResult).habitId, 'habit-2');

    final records = completionsValueOf(await repository.readAll());
    expect(records, hasLength(2));
    expect(records.map((record) => record.habitId).toSet(), {
      'habit-1',
      'habit-2',
    });
    expect(
      records.every((record) => record.dateKey == completionTestDate),
      isTrue,
    );
    expect(store.putCalls, 2);
  });
}
