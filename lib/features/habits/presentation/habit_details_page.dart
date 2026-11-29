import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_state.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_details_body.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_failure_view.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_missing_view.dart';
import 'package:material_ui/material_ui.dart';

/// Shows one stored habit and exposes edit/delete actions.
class HabitDetailsPage extends StatefulWidget {
  const HabitDetailsPage({super.key, required this.id});

  final String id;

  @override
  State<HabitDetailsPage> createState() => _HabitDetailsPageState();
}

class _HabitDetailsPageState extends State<HabitDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<HabitListCubit>().load();
  }

  Future<void> _delete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('Delete “${habit.name}”? This cannot be undone.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final deleted = await context.read<HabitListCubit>().delete(habit.id);
    if (deleted && mounted) context.go(RouteNames.habits);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HabitListCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit details'),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.go(RouteNames.habitEditPath(widget.id)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () {
              final habit = cubit.find(widget.id);
              if (habit != null) unawaited(_delete(habit));
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: BlocBuilder<HabitListCubit, HabitListState>(
        builder: (context, state) {
          if (state.status == HabitListStatus.failure) {
            return HabitFailureView(
              message: state.errorMessage ?? 'Habit could not be loaded.',
              onRetry: () => cubit.load(force: true),
            );
          }
          final habit = cubit.find(widget.id);
          if (habit == null) {
            if (state.status == HabitListStatus.success) {
              return HabitMissingView(
                onBack: () => context.go(RouteNames.habits),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          return HabitDetailsBody(habit: habit);
        },
      ),
    );
  }
}
