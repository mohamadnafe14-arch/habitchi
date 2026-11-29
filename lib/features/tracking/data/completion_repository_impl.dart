import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/completion_coordinator.dart';
import 'package:habitchi/features/tracking/data/completion_key.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/completion_validator.dart';
import 'package:habitchi/features/tracking/data/completion_writer.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CompletionRepository)
class CompletionRepositoryImpl implements CompletionRepository {
  CompletionRepositoryImpl(this._writer);

  final CompletionWriter _writer;
  final CompletionCoordinator _coordinator = CompletionCoordinator();

  @override
  Future<Result<HabitCompletion>> complete(String habitId, String dateKey) {
    return _guard<HabitCompletion>(() async {
      final failure = validateCompletionRequest(
        habitId: habitId,
        dateKey: dateKey,
      );
      if (failure != null) return _left(failure);
      final key = completionKey(habitId, dateKey);
      return _coordinator.run(key, () => _writer.write(habitId, dateKey, key));
    });
  }

  @override
  Future<Result<void>> undo(String habitId, String dateKey) {
    return _guard<void>(() async {
      final failure = validateCompletionRequest(
        habitId: habitId,
        dateKey: dateKey,
      );
      if (failure != null) return _left(failure);
      final key = completionKey(habitId, dateKey);
      return _coordinator.run(key, () => _writer.delete(key));
    });
  }

  @override
  Future<Result<List<HabitCompletion>>> readForDate(String dateKey) {
    return _guard<List<HabitCompletion>>(() async {
      final failure = validateDateKey(dateKey);
      if (failure != null) return _left(failure);
      final result = await readAll();
      return result.fold(
        (failure) => Left<Failure, List<HabitCompletion>>(failure),
        (all) => Right<Failure, List<HabitCompletion>>(
          all.where((completion) => completion.dateKey == dateKey).toList(),
        ),
      );
    });
  }

  @override
  Future<Result<List<HabitCompletion>>> readAll() {
    return _guard<List<HabitCompletion>>(() async {
      final result = await _writer.readAll();
      return result.fold(
        (failure) => Left<Failure, List<HabitCompletion>>(failure),
        (completions) {
          for (final completion in completions) {
            final failure = validateHabitCompletion(completion);
            if (failure != null) {
              return Left<Failure, List<HabitCompletion>>(failure);
            }
          }
          return Right<Failure, List<HabitCompletion>>(completions);
        },
      );
    });
  }

  Future<Result<T>> _guard<T>(Future<Result<T>> Function() operation) async {
    try {
      return await operation();
    } catch (error) {
      return Left<Failure, T>(
        UnexpectedFailure('Completion operation could not run.', cause: error),
      );
    }
  }
}

Future<Result<T>> _left<T>(Failure failure) async => Left<Failure, T>(failure);
