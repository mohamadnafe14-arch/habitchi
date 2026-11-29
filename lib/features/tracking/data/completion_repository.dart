import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';

/// Local completion persistence with explicit complete/undo semantics.
abstract interface class CompletionRepository {
  /// Completes a habit/day once and returns the persisted record.
  ///
  /// Repeating a retained historical completion is idempotent even if the
  /// original habit no longer exists.
  Future<Result<HabitCompletion>> complete(String habitId, String dateKey);

  /// Removes a completion; a missing record succeeds.
  Future<Result<void>> undo(String habitId, String dateKey);

  /// Returns stored completions for one local calendar day.
  Future<Result<List<HabitCompletion>>> readForDate(String dateKey);

  /// Returns all stored completion records.
  Future<Result<List<HabitCompletion>>> readAll();
}
