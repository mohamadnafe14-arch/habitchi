import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_state.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_editor_fields.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_failure_view.dart';
import 'package:material_ui/material_ui.dart';

/// Create/edit screen with a single save action.
class HabitEditorPage extends StatelessWidget {
  const HabitEditorPage({super.key, this.id, this.edit = false});

  final String? id;
  final bool edit;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HabitEditorCubit, HabitEditorState>(
      listener: (context, state) async {
        if (state.status != HabitEditorStatus.saved) return;
        await context.read<HabitListCubit>().load(force: true);
        if (context.mounted) context.go(RouteNames.habits);
      },
      builder: (context, state) {
        final cubit = context.read<HabitEditorCubit>();
        return Scaffold(
          appBar: AppBar(title: Text(edit ? 'Edit habit' : 'New habit')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: _body(context, state, cubit),
            ),
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    HabitEditorState state,
    HabitEditorCubit cubit,
  ) {
    if (state.status == HabitEditorStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == HabitEditorStatus.loadFailure) {
      return HabitFailureView(
        message: state.errorMessage ?? 'Habit could not be loaded.',
        onRetry: () => cubit.startEdit(id ?? ''),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (state.status == HabitEditorStatus.saveFailure)
          HabitFailureView(
            message: state.errorMessage ?? 'Habit could not be saved.',
            onRetry: cubit.save,
          ),
        HabitEditorFields(input: state.input, cubit: cubit),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: state.isBusy ? null : () => unawaited(cubit.save()),
          child: Text(state.isBusy ? 'Saving…' : 'Save habit'),
        ),
      ],
    );
  }
}
