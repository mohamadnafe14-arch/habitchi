import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/daily_home_test_harness.dart';
import '../../helpers/daily_tracking_test_data.dart';
import '../../helpers/habit_test_data.dart';

void main() {
  testWidgets('shows a loading state before the first load completes', (
    tester,
  ) async {
    final gate = Completer<void>();
    final harness = DailyHomeHarness();
    addTearDown(harness.close);
    harness.habits.readAllGate = gate.future;

    await pumpDailyHome(tester, harness);
    await tester.pump();

    expect(find.byKey(const Key('daily-home-loading')), findsOneWidget);
    expect(find.byKey(const Key('daily-progress-text')), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('daily-progress-text')), findsOneWidget);
  });

  testWidgets('renders scheduled habits, date and progress from Cubit state', (
    tester,
  ) async {
    final harness = DailyHomeHarness(
      initialCompletions: <HabitCompletion>[dailyCompletion('h1')],
    );
    addTearDown(harness.close);

    await pumpDailyHome(tester, harness);
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Habitchi'), findsOneWidget);
    expect(find.byKey(const Key('daily-date-label')), findsOneWidget);
    expect(find.text('Monday, January 5, 2026'), findsOneWidget);
    expect(find.text('1 of 2 complete'), findsOneWidget);
    expect(find.byKey(const Key('daily-habit-h1')), findsOneWidget);
    expect(find.byKey(const Key('daily-habit-h2')), findsOneWidget);
    expect(find.text('Off day'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('daily-habit-h1')),
        matching: find.byIcon(Icons.undo),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows an empty state when no habits are scheduled', (
    tester,
  ) async {
    final harness = DailyHomeHarness(
      initialHabits: <Habit>[
        validHabit(id: 'off', name: 'Off day', weekdays: const <int>[2, 4]),
      ],
    );
    addTearDown(harness.close);

    await pumpDailyHome(tester, harness);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('daily-empty-state')), findsOneWidget);
    expect(find.text('No habits scheduled for today'), findsOneWidget);
    expect(find.text('0 of 0 complete'), findsOneWidget);
  });
}
