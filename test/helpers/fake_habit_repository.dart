import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_failure.dart';
import 'package:habitchi/features/habits/data/habit_input.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';

/// In-memory repository double for Cubit and widget tests.
class FakeHabitRepository implements HabitRepository {
  FakeHabitRepository([List<Habit> habits = const []]) {
    _habits = [...habits];
  }

  late List<Habit> _habits;
  Failure? readAllFailure;
  Failure? readFailure;
  Object? readError;
  Failure? saveFailure;
  Object? saveError;
  Failure? deleteFailure;
  Object? readAllError;
  int readAllCalls = 0;
  int readCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  Future<void>? saveGate;
  Future<void>? readGate;
  Future<void>? readAllGate;
  Future<void>? deleteGate;

  @override
  Future<Result<List<Habit>>> readAll() async {
    readAllCalls++;
    final snapshot = [..._habits];
    if (readAllError != null) {
      throw readAllError!;
    }
    if (readAllFailure != null) {
      return Left<Failure, List<Habit>>(readAllFailure!);
    }
    if (readAllGate != null) await readAllGate!;
    return Right<Failure, List<Habit>>(snapshot);
  }

  @override
  Future<Result<Habit>> read(String id) async {
    readCalls++;
    if (readGate != null) await readGate!;
    if (readError != null) throw readError!;
    if (readFailure != null) return Left<Failure, Habit>(readFailure!);
    for (final habit in _habits) {
      if (habit.id == id) return Right<Failure, Habit>(habit);
    }
    return Left<Failure, Habit>(HabitNotFoundFailure(id));
  }

  @override
  Future<Result<Habit>> create(HabitInput input) async {
    createCalls++;
    if (saveGate != null) await saveGate!;
    if (saveError != null) throw saveError!;
    if (saveFailure != null) return Left<Failure, Habit>(saveFailure!);
    return input.toHabit().fold((failure) => Left<Failure, Habit>(failure), (
      habit,
    ) {
      final stored = habit.copyWith(id: 'habit-${_habits.length + 1}');
      _habits.add(stored);
      return Right<Failure, Habit>(stored);
    });
  }

  @override
  Future<Result<Habit>> update(String id, HabitInput input) async {
    updateCalls++;
    if (saveGate != null) await saveGate!;
    if (saveError != null) throw saveError!;
    if (saveFailure != null) return Left<Failure, Habit>(saveFailure!);
    final existing = await read(id);
    return existing.fold((failure) => Left<Failure, Habit>(failure), (habit) {
      final updated = input
          .toHabit(id: habit.id)
          .fold((failure) => null, (value) => value);
      if (updated == null) {
        return Left<Failure, Habit>(const ValidationFailure('Invalid habit.'));
      }
      _habits[_habits.indexOf(habit)] = updated;
      return Right<Failure, Habit>(updated);
    });
  }

  @override
  Future<Result<void>> delete(String id) async {
    deleteCalls++;
    if (deleteGate != null) await deleteGate!;
    if (deleteFailure != null) return Left<Failure, void>(deleteFailure!);
    final existing = await read(id);
    return existing.fold((failure) => Left<Failure, void>(failure), (habit) {
      _habits.remove(habit);
      return const Right<Failure, void>(null);
    });
  }
}
