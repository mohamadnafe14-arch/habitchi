import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/daily_home_test_harness.dart';
import '../../helpers/daily_tracking_test_data.dart';

void main() {
  testWidgets('complete replaces the action with pending and blocks repeats', (
    tester,
  ) async {
    final gate = Completer<void>();
    final harness = DailyHomeHarness();
    addTearDown(harness.close);
    harness.completions.completeGatesByHabit['h1'] = gate.future;

    await pumpDailyHome(tester, harness);
    await tester.pumpAndSettle();

    final action = find.byKey(const Key('daily-action-h1'));
    await tester.tap(action);
    await tester.pump();

    expect(action, findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('daily-habit-h1')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('daily-habit-h1')));
    await tester.pump();
    expect(harness.completions.completeCalls, 1);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 complete'), findsOneWidget);
    expect(find.byKey(const Key('daily-action-h1')), findsOneWidget);
  });

  testWidgets('undo clears a completion and updates progress', (tester) async {
    final harness = DailyHomeHarness(
      initialCompletions: <HabitCompletion>[dailyCompletion('h1')],
    );
    addTearDown(harness.close);

    await pumpDailyHome(tester, harness);
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 complete'), findsOneWidget);

    await tester.tap(find.byKey(const Key('daily-action-h1')));
    await tester.pumpAndSettle();

    expect(harness.completions.undoCalls, 1);
    expect(find.text('0 of 2 complete'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('daily-habit-h1')),
        matching: find.byIcon(Icons.check_circle_outline),
      ),
      findsOneWidget,
    );
  });
}
