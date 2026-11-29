import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_state.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_failure_view.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_list_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Lists stored habits and starts the create flow.
class HabitListPage extends StatefulWidget {
  const HabitListPage({super.key});

  @override
  State<HabitListPage> createState() => _HabitListPageState();
}

class _HabitListPageState extends State<HabitListPage> {
  @override
  void initState() {
    super.initState();
    context.read<HabitListCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(RouteNames.habitCreate),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<HabitListCubit, HabitListState>(
        builder: (context, state) {
          if (state.isBusy && state.habits.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == HabitListStatus.failure) {
            return HabitFailureView(
              message: state.errorMessage ?? 'Habits could not be loaded.',
              onRetry: () => context.read<HabitListCubit>().load(force: true),
            );
          }
          if (state.habits.isEmpty) {
            return const Center(
              child: Text('No habits yet. Add your first one.'),
            );
          }
          return ListView(
            children: [
              for (final habit in state.habits)
                HabitListTile(
                  habit: habit,
                  onTap: () =>
                      context.push(RouteNames.habitDetailsPath(habit.id)),
                ),
            ],
          );
        },
      ),
    );
  }
}
