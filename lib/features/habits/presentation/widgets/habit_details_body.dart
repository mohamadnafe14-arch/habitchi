import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_options.dart';
import 'package:habitchi/features/habits/presentation/habit_schedule_text.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_visual.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only presentation of one stored habit.
class HabitDetailsBody extends StatelessWidget {
  const HabitDetailsBody({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final category = habit.categoryKey.toHabitCategory();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        CircleAvatar(
          radius: 40,
          backgroundColor: HabitVisual.color(habit.colorKey),
          foregroundColor: Colors.white,
          child: Icon(HabitVisual.icon(habit.iconKey), size: 40),
        ),
        const SizedBox(height: 20),
        Text(habit.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        if (habit.description.isNotEmpty) Text(habit.description),
        const SizedBox(height: 24),
        Text('Category: ${category?.label ?? 'Uncategorized'}'),
        const SizedBox(height: 8),
        Text('Schedule: ${habitScheduleText(habit.weekdays)}'),
      ],
    );
  }
}
