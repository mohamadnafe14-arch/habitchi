import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_editor_test_harness.dart';

void main() {
  testWidgets('save creates the habit, refreshes the list, and navigates', (
    tester,
  ) async {
    final repository = FakeHabitRepository();
    final editor = HabitEditorCubit(repository)..startCreate();
    fillHabitEditor(editor);
    final list = HabitListCubit(repository);
    final router = habitEditorRouter(editor, list);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save habit'));
    await tester.tap(find.text('Save habit'));
    await tester.pumpAndSettle();

    expect(repository.createCalls, 1);
    expect(list.state.habits, hasLength(1));
    expect(router.state.uri.path, '/habits');
  });

  testWidgets('cancel returns to the habits list', (tester) async {
    final repository = FakeHabitRepository();
    final editor = HabitEditorCubit(repository)..startCreate();
    final router = habitEditorRouter(editor, HabitListCubit(repository));

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/habits');
  });
}
