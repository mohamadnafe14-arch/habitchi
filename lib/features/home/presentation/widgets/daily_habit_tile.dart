import 'dart:async';

import 'package:habitchi/features/habits/data/habit_options.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_visual.dart';
import 'package:habitchi/features/tracking/presentation/daily_habit_item.dart';
import 'package:material_ui/material_ui.dart';

/// One scheduled habit with its state-driven complete/undo action.
class DailyHabitTile extends StatelessWidget {
  const DailyHabitTile({
    super.key,
    required this.item,
    required this.pending,
    required this.onComplete,
    required this.onUndo,
  });

  final DailyHabitItem item;
  final bool pending;
  final Future<void> Function() onComplete;
  final Future<void> Function() onUndo;

  @override
  Widget build(BuildContext context) {
    final habit = item.habit;
    final category = habit.categoryKey.toHabitCategory();
    return Card(
      child: ListTile(
        key: Key('daily-habit-${habit.id}'),
        leading: CircleAvatar(
          backgroundColor: HabitVisual.color(habit.colorKey),
          foregroundColor: Colors.white,
          child: Icon(HabitVisual.icon(habit.iconKey)),
        ),
        title: Text(
          habit.name,
          style: item.isCompleted
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text(category?.label ?? 'Uncategorized'),
        trailing: pending
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                key: Key('daily-action-${habit.id}'),
                icon: Icon(
                  item.isCompleted ? Icons.undo : Icons.check_circle_outline,
                ),
                tooltip: item.isCompleted ? 'Undo' : 'Complete',
                onPressed: () =>
                    unawaited(item.isCompleted ? onUndo() : onComplete()),
              ),
      ),
    );
  }
}
