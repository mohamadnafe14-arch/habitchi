import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';

/// In-memory completion repository double for Cubit tests.
class FakeCompletionRepository implements CompletionRepository {
  FakeCompletionRepository([List<HabitCompletion> completions = const []]) {
    _completions = [...completions];
  }

  late List<HabitCompletion> _completions;
  Failure? completeFailure;
  Failure? undoFailure;
  Failure? readForDateFailure;
  Object? completeError;
  Object? undoError;
  Object? readForDateError;
  Future<void>? completeGate;
  final Map<String, Future<void>> completeGatesByHabit =
      <String, Future<void>>{};
  Future<void>? undoGate;
  Future<void>? readForDateGate;
  final List<String> completeDateKeys = <String>[];
  final List<String> undoDateKeys = <String>[];
  final List<String> readDateKeys = <String>[];

  int get completeCalls => completeDateKeys.length;
  int get undoCalls => undoDateKeys.length;
  int get readForDateCalls => readDateKeys.length;

  @override
  Future<Result<HabitCompletion>> complete(
    String habitId,
    String dateKey,
  ) async {
    completeDateKeys.add(dateKey);
    final gate = completeGatesByHabit[habitId] ?? completeGate;
    if (gate != null) await gate;
    if (completeError != null) throw completeError!;
    if (completeFailure != null) return Left(completeFailure!);
    final completion = HabitCompletion(
      id: 'completion-${_completions.length + 1}',
      habitId: habitId,
      dateKey: dateKey,
      completedAtMillis: 0,
    );
    _completions.add(completion);
    return Right(completion);
  }

  @override
  Future<Result<void>> undo(String habitId, String dateKey) async {
    undoDateKeys.add(dateKey);
    if (undoGate != null) await undoGate!;
    if (undoError != null) throw undoError!;
    if (undoFailure != null) return Left(undoFailure!);
    _completions.removeWhere(
      (item) => item.habitId == habitId && item.dateKey == dateKey,
    );
    return const Right(null);
  }

  @override
  Future<Result<List<HabitCompletion>>> readForDate(String dateKey) async {
    readDateKeys.add(dateKey);
    if (readForDateGate != null) await readForDateGate!;
    if (readForDateError != null) throw readForDateError!;
    if (readForDateFailure != null) return Left(readForDateFailure!);
    return Right(
      _completions.where((item) => item.dateKey == dateKey).toList(),
    );
  }

  @override
  Future<Result<List<HabitCompletion>>> readAll() async {
    if (readForDateError != null) throw readForDateError!;
    if (readForDateFailure != null) return Left(readForDateFailure!);
    return Right([..._completions]);
  }
}
