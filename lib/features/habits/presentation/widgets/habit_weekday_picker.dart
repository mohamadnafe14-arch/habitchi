import 'package:habitchi/features/habits/data/habit_options.dart';
import 'package:material_ui/material_ui.dart';

/// Weekday selection chips shared by the create and edit forms.
class HabitWeekdayPicker extends StatelessWidget {
  const HabitWeekdayPicker({
    super.key,
    required this.selected,
    required this.onToggle,
    this.enabled = true,
  });

  final Set<int> selected;
  final void Function(int day) onToggle;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final day in HabitWeekdays.all)
          FilterChip(
            label: Text(HabitWeekdays.label(day)),
            selected: selected.contains(day),
            onSelected: enabled ? (_) => onToggle(day) : null,
          ),
      ],
    );
  }
}
