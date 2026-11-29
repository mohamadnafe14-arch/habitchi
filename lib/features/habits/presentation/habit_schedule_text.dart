import 'package:habitchi/features/habits/data/habit_options.dart';

/// Human-readable summary of a habit's weekly schedule.
String habitScheduleText(Iterable<int> weekdays) {
  final days = [...weekdays]..sort();
  if (days.isEmpty) return 'No days selected';
  if (days.length == HabitWeekdays.all.length) return 'Every day';
  return days.map(HabitWeekdays.label).join(', ');
}
