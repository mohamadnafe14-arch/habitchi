import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_page.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_page.dart';

GoRouter habitEditorRouter(HabitEditorCubit editor, HabitListCubit list) {
  return GoRouter(
    initialLocation: '/habits',
    routes: <RouteBase>[
      GoRoute(
        path: '/habits',
        builder: (context, state) =>
            BlocProvider.value(value: list, child: const HabitListPage()),
      ),
      GoRoute(
        path: '/habits/new',
        builder: (context, state) => MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<HabitEditorCubit>.value(value: editor),
            BlocProvider<HabitListCubit>.value(value: list),
          ],
          child: const HabitEditorPage(),
        ),
      ),
    ],
  );
}

void fillHabitEditor(HabitEditorCubit cubit) {
  cubit
    ..setName('Read')
    ..setDescription('Daily reading')
    ..setIcon('book')
    ..setColor('purple')
    ..setCategory('learning')
    ..toggleWeekday(1);
}
