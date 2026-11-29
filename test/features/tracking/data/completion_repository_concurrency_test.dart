import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/result/result.dart';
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

class _GatedStore extends HabitCompletionBoxStore {
  _GatedStore(this._real, this._gate) : super(CompletionBoxOpener());

  final HabitCompletionBoxStore _real;
  final Future<void> _gate;
  final Completer<void> putStarted = Completer<void>();

  int putCalls = 0;

  @override
  Future<Result<HabitCompletion?>> read(String key) => _real.read(key);

  @override
  Future<Result<List<HabitCompletion>>> readAll() => _real.readAll();

  @override
  Future<Result<void>> delete(String key) => _real.delete(key);

  @override
  Future<Result<void>> put(String key, HabitCompletion completion) async {
    putCalls++;
    if (!putStarted.isCompleted) putStarted.complete();
    await _gate;
    return _real.put(key, completion);
  }
}

void main() {
  late Directory dir;
  late Box<HabitCompletion> box;
  late Completer<void> gate;
  late _GatedStore store;
  late CompletionRepository repository;

  setUp(() async {
    dir = await initTestHive();
    box = await Hive.openBox<HabitCompletion>(HiveBoxNames.habitCompletions);
    gate = Completer<void>();
    final realStore = HabitCompletionBoxStore(CompletionBoxOpener())
      ..useBoxForTesting(box);
    store = _GatedStore(realStore, gate.future);
    repository = CompletionRepositoryImpl(
      CompletionWriter(
        store,
        FakeHabitRepository([validHabit(id: 'habit-1')]),
        FakeTodayProvider(DateTime.utc(2026, 1, 5)),
      ),
    );
  });

  tearDown(() async => closeTestHive(dir));

  test(
    'concurrent completion calls coalesce to one persisted record',
    () async {
      final first = repository.complete('habit-1', completionTestDate);
      await store.putStarted.future;
      final second = repository.complete('habit-1', completionTestDate);

      expect(second, same(first));

      gate.complete();
      final results = await Future.wait([first, second]);
      expect(results[0], results[1]);
      expect(store.putCalls, 1);
      expect(completionsValueOf(await repository.readAll()), hasLength(1));
    },
  );
}
