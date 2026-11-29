import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_input.dart';

/// Builds editable form state from a persisted habit.
HabitInput inputFromHabit(Habit habit) {
  return HabitInput(
    name: habit.name,
    description: habit.description,
    iconKey: habit.iconKey,
    colorKey: habit.colorKey,
    categoryKey: habit.categoryKey,
    weekdays: habit.weekdays.toSet(),
  );
}
