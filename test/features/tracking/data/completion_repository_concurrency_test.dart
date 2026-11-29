import 'dart:async';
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

  test('complete then undo leaves no completion', () async {
    final gate = Completer<void>();
    store.putGate = gate.future;
    final complete = repository.complete('habit-1', completionTestDate);
    await store.putStarted.future;
    final undo = repository.undo('habit-1', completionTestDate);
    gate.complete();
    await Future.wait([complete, undo]);
    expect(completionsValueOf(await repository.readAll()), isEmpty);
  });

  test('undo then complete leaves one completion', () async {
    await repository.complete('habit-1', completionTestDate);
    final gate = Completer<void>();
    store.deleteGate = gate.future;
    final undo = repository.undo('habit-1', completionTestDate);
    await store.deleteStarted.future;
    final complete = repository.complete('habit-1', completionTestDate);
    gate.complete();
    await Future.wait([undo, complete]);
    expect(completionsValueOf(await repository.readAll()), hasLength(1));
  });

  test('two complete calls share one persisted record', () async {
    final gate = Completer<void>();
    store.putGate = gate.future;
    final first = repository.complete('habit-1', completionTestDate);
    await store.putStarted.future;
    final second = repository.complete('habit-1', completionTestDate);
    gate.complete();
    final results = await Future.wait([first, second]);
    expect(results[0], results[1]);
    expect(store.putCalls, 1);
    expect(completionsValueOf(await repository.readAll()), hasLength(1));
  });

  test('different keys progress independently', () async {
    final gate = Completer<void>();
    store
      ..gatePutFor = 'habit-1'
      ..putGate = gate.future;
    final first = repository.complete('habit-1', completionTestDate);
    await store.putStarted.future;
    final secondDone = Completer<void>();
    unawaited(
      repository
          .complete('habit-2', completionTestDate)
          .then((_) => secondDone.complete()),
    );
    await secondDone.future;
    gate.complete();
    await first;
    expect(completionsValueOf(await repository.readAll()), hasLength(2));
  });
}
