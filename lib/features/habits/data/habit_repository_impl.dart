import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_box_store.dart';
import 'package:habitchi/features/habits/data/habit_failure.dart';
import 'package:habitchi/features/habits/data/habit_input.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/habits/data/habit_validator.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: HabitRepository)
class HabitRepositoryImpl implements HabitRepository {
  HabitRepositoryImpl(this._store);

  final HabitBoxStore _store;

  @visibleForTesting
  void useBoxForTesting(Box<Habit> box) => _store.useBoxForTesting(box);

  @override
  Future<Result<List<Habit>>> readAll() async {
    final result = await _store.readAll();
    return result.fold((failure) => Left<Failure, List<Habit>>(failure), (
      habits,
    ) {
      for (final habit in habits) {
        final failure = _validate(habit);
        if (failure != null) return Left<Failure, List<Habit>>(failure);
      }
      final sorted = [...habits]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return Right<Failure, List<Habit>>(sorted);
    });
  }

  @override
  Future<Result<Habit>> read(String id) async {
    final found = await _store.read(id);
    return found.fold((failure) => Left<Failure, Habit>(failure), (habit) {
      if (habit == null) {
        return Left<Failure, Habit>(HabitNotFoundFailure(id));
      }
      if (habit.id != id) {
        return const Left<Failure, Habit>(
          ValidationFailure('Habit id does not match its storage key.'),
        );
      }
      final validation = _validate(habit);
      if (validation != null) return Left<Failure, Habit>(validation);
      return Right<Failure, Habit>(habit);
    });
  }

  @override
  Future<Result<Habit>> create(HabitInput input) {
    return input.toHabit().fold<Future<Result<Habit>>>(
      (failure) async => Left<Failure, Habit>(failure),
      (habit) => _save(habit),
    );
  }

  @override
  Future<Result<Habit>> update(String id, HabitInput input) async {
    final existing = await read(id);
    return existing.fold<Future<Result<Habit>>>(
      (failure) async => Left<Failure, Habit>(failure),
      (habit) async {
        final built = input.toHabit(id: habit.id);
        return built.fold(
          (failure) => Left<Failure, Habit>(failure),
          (updated) => _save(updated),
        );
      },
    );
  }

  @override
  Future<Result<void>> delete(String id) async {
    final existing = await read(id);
    return existing.fold<Future<Result<void>>>(
      (failure) async => Left<Failure, void>(failure),
      (_) => _store.delete(id),
    );
  }

  Future<Result<Habit>> _save(Habit habit) async {
    final result = await _store.put(habit);
    return result.fold(
      (failure) => Left<Failure, Habit>(failure),
      (_) => Right<Failure, Habit>(habit),
    );
  }

  Failure? _validate(Habit habit) {
    return validateHabitFields(
      id: habit.id,
      name: habit.name,
      description: habit.description,
      iconKey: habit.iconKey,
      colorKey: habit.colorKey,
      categoryKey: habit.categoryKey,
      weekdays: habit.weekdays,
    );
  }
}
