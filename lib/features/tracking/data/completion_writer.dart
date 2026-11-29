import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/tracking/data/completion_validator.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';
import 'package:habitchi/features/tracking/data/today_provider.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Creates one completion after confirming its habit and key are usable.
@lazySingleton
class CompletionWriter {
  const CompletionWriter(this._store, this._habits, this._today);

  final HabitCompletionBoxStore _store;
  final HabitRepository _habits;
  final TodayProvider _today;

  static const Uuid _uuid = Uuid();

  Future<Result<List<HabitCompletion>>> readAll() => _store.readAll();

  Future<Result<void>> delete(String key) => _store.delete(key);

  Future<Result<HabitCompletion>> write(
    String habitId,
    String dateKey,
    String key,
  ) async {
    final existing = await _store.read(key);
    return existing.fold<Future<Result<HabitCompletion>>>(
      (failure) async => Left<Failure, HabitCompletion>(failure),
      (stored) async {
        if (stored != null) {
          final failure = validateHabitCompletion(stored);
          if (failure != null) return Left<Failure, HabitCompletion>(failure);
          return Right<Failure, HabitCompletion>(stored);
        }
        final habit = await _habits.read(habitId);
        return habit.fold(
          (failure) => Left<Failure, HabitCompletion>(failure),
          (_) async {
            final completion = HabitCompletion(
              id: _uuid.v4(),
              habitId: habitId,
              dateKey: dateKey,
              completedAtMillis: _today.now().millisecondsSinceEpoch,
            );
            final saved = await _store.put(key, completion);
            return saved.fold(
              (failure) => Left<Failure, HabitCompletion>(failure),
              (_) => Right<Failure, HabitCompletion>(completion),
            );
          },
        );
      },
    );
  }
}
