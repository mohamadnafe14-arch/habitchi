import 'package:habitchi/features/habits/data/habit.dart';

/// One immutable row in the daily tracking list.
class DailyHabitItem {
  const DailyHabitItem({required this.habit, required this.isCompleted});

  final Habit habit;
  final bool isCompleted;

  DailyHabitItem copyWith({Habit? habit, bool? isCompleted}) {
    return DailyHabitItem(
      habit: habit ?? this.habit,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DailyHabitItem &&
        other.habit == habit &&
        other.isCompleted == isCompleted;
  }

  @override
  int get hashCode => Object.hash(habit, isCompleted);
}
