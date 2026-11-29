import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_page.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_test_data.dart';
import '../../../helpers/pump_app.dart';

Widget _page(
  HabitEditorCubit editor,
  HabitListCubit list, {
  bool edit = false,
}) {
  return MultiBlocProvider(
    providers: <BlocProvider<dynamic>>[
      BlocProvider<HabitEditorCubit>.value(value: editor),
      BlocProvider<HabitListCubit>.value(value: list),
    ],
    child: HabitEditorPage(edit: edit),
  );
}

void main() {
  testWidgets('renders the create form and toggles a weekday', (tester) async {
    final repository = FakeHabitRepository(<Habit>[]);
    final editor = HabitEditorCubit(repository)..startCreate();
    final list = HabitListCubit(repository);

    await pumpTestApp(tester, _page(editor, list));

    expect(find.text('New habit'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Save habit'), findsOneWidget);

    await tester.tap(find.byType(FilterChip).first);
    await tester.pump();

    expect(editor.state.input.weekdays, contains(1));
  });

  testWidgets('renders the edit title for an existing habit', (tester) async {
    final repository = FakeHabitRepository(<Habit>[validHabit()]);
    final editor = HabitEditorCubit(repository);
    await editor.startEdit('habit-1');
    final list = HabitListCubit(repository);

    await pumpTestApp(tester, _page(editor, list, edit: true));

    expect(find.text('Edit habit'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
  });
}
