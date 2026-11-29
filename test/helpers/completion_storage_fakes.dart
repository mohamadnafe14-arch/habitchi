import 'dart:async';

import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mocktail/mocktail.dart';

/// Test store that can gate writes and deletes without timing delays.
class GatedCompletionStore extends HabitCompletionBoxStore {
  GatedCompletionStore(this.real) : super(CompletionBoxOpener());

  final HabitCompletionBoxStore real;
  String? gatePutFor;
  Future<void>? putGate;
  Future<void>? deleteGate;
  final Completer<void> putStarted = Completer<void>();
  final Completer<void> deleteStarted = Completer<void>();
  int putCalls = 0;
  int deleteCalls = 0;

  @override
  Future<Result<List<HabitCompletion>>> readAll() => real.readAll();

  @override
  Future<Result<HabitCompletion?>> read(String key) => real.read(key);

  @override
  Future<Result<void>> put(String key, HabitCompletion completion) async {
    putCalls++;
    _signal(putStarted);
    if (gatePutFor == null || key == gatePutFor) {
      final gate = putGate;
      if (gate != null) await gate;
    }
    return real.put(key, completion);
  }

  @override
  Future<Result<void>> delete(String key) async {
    deleteCalls++;
    _signal(deleteStarted);
    final gate = deleteGate;
    if (gate != null) await gate;
    return real.delete(key);
  }

  void _signal(Completer<void> completer) {
    if (!completer.isCompleted) completer.complete();
  }
}

/// Switchable Hive box double for failure and retry tests.
class SwitchableCompletionBox extends Mock implements Box<HabitCompletion> {
  final Map<dynamic, HabitCompletion> _records = {};
  bool failOpen = false;
  bool failRead = false;
  bool failWrite = false;
  bool failDelete = false;

  @override
  bool get isOpen {
    if (failOpen) throw StateError('open failed');
    return true;
  }

  @override
  Iterable<dynamic> get keys {
    if (failRead) throw StateError('read failed');
    return _records.keys;
  }

  @override
  HabitCompletion? get(dynamic key, {HabitCompletion? defaultValue}) {
    if (failRead) throw StateError('read failed');
    return _records[key] ?? defaultValue;
  }

  @override
  Future<void> put(dynamic key, HabitCompletion value) async {
    if (failWrite) throw StateError('write failed');
    _records[key] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    if (failDelete) throw StateError('delete failed');
    _records.remove(key);
  }

  @override
  int get length => _records.length;

  @override
  bool containsKey(dynamic key) => _records.containsKey(key);
}
