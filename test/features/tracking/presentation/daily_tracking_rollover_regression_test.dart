import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/daily_tracking_test_data.dart';
import '../../../helpers/fake_completion_repository.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';

void main() {
  testWidgets('midnight load bypasses a previous-day in-flight load', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    final firstGate = Completer<void>();
    final secondGate = Completer<void>();
    final habits = FakeHabitRepository(<Habit>[
      validHabit(id: 'day-a', weekdays: const <int>[1]),
      validHabit(id: 'day-b', name: 'Evening', weekdays: const <int>[2]),
    ]);
    habits.readAllGate = firstGate.future;
    final completions = FakeCompletionRepository([
      dailyCompletion('day-b', '2026-01-06'),
    ]);
    final clock = FakeTodayProvider(DateTime(2026, 1, 5, 23, 59, 30));
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: clock,
    );

    unawaited(cubit.start());
    await tester.pumpAndSettle();
    expect(habits.readAllCalls, 1);
    expect(cubit.state.status, DailyTrackingStatus.loading);

    clock.setNow(DateTime(2026, 1, 6));
    habits.readAllGate = secondGate.future;
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(habits.readAllCalls, 2);

    secondGate.complete();
    await tester.pumpAndSettle();
    expect(cubit.state.dateKey, '2026-01-06');
    expect(cubit.state.items.single.habit.id, 'day-b');
    expect(cubit.state.items.single.isCompleted, isTrue);

    firstGate.complete();
    await tester.pumpAndSettle();
    expect(cubit.state.dateKey, '2026-01-06');
    expect(cubit.state.items.single.habit.id, 'day-b');
    expect(completions.readDateKeys, contains('2026-01-05'));
    expect(completions.readDateKeys, contains('2026-01-06'));
    await cubit.close();
  });
}
