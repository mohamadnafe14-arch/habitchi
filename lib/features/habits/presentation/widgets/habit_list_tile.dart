import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_options.dart';
import 'package:habitchi/features/habits/presentation/habit_schedule_text.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_visual.dart';
import 'package:material_ui/material_ui.dart';

/// One habit row in the list, showing its stable visual identity.
class HabitListTile extends StatelessWidget {
  const HabitListTile({super.key, required this.habit, required this.onTap});

  final Habit habit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final category = habit.categoryKey.toHabitCategory();
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: HabitVisual.color(habit.colorKey),
        foregroundColor: Colors.white,
        child: Icon(HabitVisual.icon(habit.iconKey)),
      ),
      title: Text(habit.name),
      subtitle: Text(
        '${category?.label ?? 'Uncategorized'} · '
        '${habitScheduleText(habit.weekdays)}',
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
