import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_state.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_delete_dialog.dart';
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
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    context.read<HabitListCubit>().load();
  }

  Future<void> _delete(Habit habit) async {
    if (_deleting) return;
    final confirmed = await showHabitDeleteDialog(context, habit.name);
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    bool deleted;
    try {
      deleted = await context.read<HabitListCubit>().delete(habit.id);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
    if (deleted && mounted) context.go(RouteNames.habits);
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(RouteNames.habits);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HabitListCubit>();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _back,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Habit details'),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.push(RouteNames.habitEditPath(widget.id)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _deleting
                ? null
                : () {
                    final habit = cubit.find(widget.id);
                    if (habit != null) unawaited(_delete(habit));
                  },
            icon: _deleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline),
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
