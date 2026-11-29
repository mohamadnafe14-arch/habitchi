import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';

/// Owns the typed habits box; validation stays in the repository.
@lazySingleton
class HabitBoxStore {
  void useBoxForTesting(Box<Habit> box) => _box = box;

  Box<Habit>? _box;

  Future<Result<Box<Habit>>> open() async {
    final cached = _box;
    if (cached != null && cached.isOpen) {
      return Right<Failure, Box<Habit>>(cached);
    }
    try {
      final box = await Hive.openBox<Habit>(HiveBoxNames.habits);
      _box = box;
      return Right<Failure, Box<Habit>>(box);
    } catch (error) {
      return Left<Failure, Box<Habit>>(
        StorageFailure(
          'Habit storage could not be opened.',
          operation: 'openBox',
          cause: error,
        ),
      );
    }
  }

  Future<Result<List<Habit>>> readAll() async {
    final opened = await open();
    return opened.fold((failure) => Left<Failure, List<Habit>>(failure), (box) {
      try {
        final habits = <Habit>[];
        for (final key in box.keys) {
          final habit = box.get(key);
          if (habit == null) continue;
          if (key is! String || habit.id != key) {
            return const Left<Failure, List<Habit>>(
              ValidationFailure('Habit id does not match its storage key.'),
            );
          }
          habits.add(habit);
        }
        return Right<Failure, List<Habit>>(habits);
      } catch (error) {
        return Left<Failure, List<Habit>>(_failure('readAll', error));
      }
    });
  }

  Future<Result<Habit?>> read(String id) async {
    final opened = await open();
    return opened.fold((failure) => Left<Failure, Habit?>(failure), (box) {
      try {
        return Right<Failure, Habit?>(box.get(id));
      } catch (error) {
        return Left<Failure, Habit?>(_failure('read', error));
      }
    });
  }

  Future<Result<void>> put(Habit habit) async {
    final opened = await open();
    return opened.fold((failure) => Left<Failure, void>(failure), (box) async {
      try {
        await box.put(habit.id, habit);
        return const Right<Failure, void>(null);
      } catch (error) {
        return Left<Failure, void>(_failure('write', error));
      }
    });
  }

  Future<Result<void>> delete(String id) async {
    final opened = await open();
    return opened.fold((failure) => Left<Failure, void>(failure), (box) async {
      try {
        await box.delete(id);
        return const Right<Failure, void>(null);
      } catch (error) {
        return Left<Failure, void>(_failure('delete', error));
      }
    });
  }

  StorageFailure _failure(String operation, Object error) {
    return StorageFailure(
      'Habit storage operation failed.',
      operation: operation,
      cause: error,
    );
  }
}
