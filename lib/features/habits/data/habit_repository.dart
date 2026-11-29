import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_input.dart';

/// Local habit persistence with explicit create/read/update/delete semantics.
abstract interface class HabitRepository {
  /// Returns all stored habits sorted by name; invalid records return Left.
  Future<Result<List<Habit>>> readAll();

  /// Returns one habit, or Left when the id is missing or the record is invalid.
  Future<Result<Habit>> read(String id);

  /// Validates input, generates a UUID, and stores a new habit.
  Future<Result<Habit>> create(HabitInput input);

  /// Replaces an existing habit while preserving its original UUID.
  Future<Result<Habit>> update(String id, HabitInput input);

  /// Removes an existing habit; a missing id returns Left.
  Future<Result<void>> delete(String id);
}
