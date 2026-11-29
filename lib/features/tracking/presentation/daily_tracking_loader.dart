import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/presentation/daily_habit_item.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_selector.dart';

/// Loads and joins daily tracking data for one local date key.
class DailyTrackingLoader {
  const DailyTrackingLoader(this._habits, this._completions);

  final HabitRepository _habits;
  final CompletionRepository _completions;

  Future<Result<List<DailyHabitItem>>> load(String dateKey) async {
    try {
      final habitResult = await _habits.readAll();
      final habitFailure = habitResult.fold<Failure?>((f) => f, (_) => null);
      if (habitFailure != null) return Left(habitFailure);

      final completionResult = await _completions.readForDate(dateKey);
      final completionFailure = completionResult.fold<Failure?>(
        (f) => f,
        (_) => null,
      );
      if (completionFailure != null) return Left(completionFailure);

      final habits = habitResult.fold<List<Habit>>((_) => const [], (v) => v);
      final completions = completionResult.fold<List<HabitCompletion>>(
        (_) => const [],
        (v) => v,
      );
      return Right(
        buildDailyItems(
          habits: habits,
          completions: completions,
          dateKey: dateKey,
        ),
      );
    } catch (error) {
      return Left(
        UnexpectedFailure('Daily habits could not be loaded.', cause: error),
      );
    }
  }
}
