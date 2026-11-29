import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/local_date_keys.dart';
import 'package:habitchi/features/tracking/presentation/daily_habit_item.dart';

/// Joins today's scheduled habits with their stored completions.
///
/// Orphan completions are ignored; they are never deleted here.
List<DailyHabitItem> buildDailyItems({
  required List<Habit> habits,
  required List<HabitCompletion> completions,
  required String dateKey,
}) {
  final weekday = LocalDateKeys.weekday(dateKey);
  final completedIds = completions.map((item) => item.habitId).toSet();
  return habits
      .where((habit) => habit.weekdays.contains(weekday))
      .map(
        (habit) => DailyHabitItem(
          habit: habit,
          isCompleted: completedIds.contains(habit.id),
        ),
      )
      .toList(growable: false);
}
