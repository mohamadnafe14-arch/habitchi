import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_editor_test_harness.dart';

void main() {
  testWidgets('all editor controls are disabled while saving', (tester) async {
    final gate = Completer<void>();
    final repository = FakeHabitRepository()..saveGate = gate.future;
    final editor = HabitEditorCubit(repository)..startCreate();
    fillHabitEditor(editor);
    final router = habitEditorRouter(editor, HabitListCubit(repository));

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    final saving = editor.save();
    await tester.pumpAndSettle();

    for (final field in tester.widgetList<TextFormField>(
      find.byType(TextFormField),
    )) {
      expect(field.enabled, isFalse);
    }
    for (final dropdown in tester.widgetList<DropdownButtonFormField>(
      find.byType(DropdownButtonFormField),
    )) {
      expect(dropdown.enabled, isFalse);
    }
    for (final chip in tester.widgetList<FilterChip>(find.byType(FilterChip))) {
      expect(chip.onSelected, isNull);
    }
    expect(
      tester.widget<TextButton>(find.byType(TextButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    gate.complete();
    await saving;
    await tester.pumpAndSettle();
  });
}
