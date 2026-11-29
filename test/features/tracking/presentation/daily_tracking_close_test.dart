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
  testWidgets('close during in-flight start ignores late work', (tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    final gate = Completer<void>();
    final habits = FakeHabitRepository(<Habit>[validHabit()]);
    habits.readAllGate = gate.future;
    final cubit = dailyCubit(
      habits: habits,
      completions: FakeCompletionRepository(),
      clock: FakeTodayProvider(DateTime(2026, 1, 5, 23, 59, 30)),
    );
    final emitted = <DailyTrackingState>[];
    cubit.stream.listen(emitted.add);
    unawaited(cubit.start());
    await tester.pumpAndSettle();
    expect(habits.readAllCalls, 1);
    expect(cubit.state.status, DailyTrackingStatus.loading);

    await cubit.close();
    final emittedAtClose = emitted.length;
    gate.complete();
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(emitted, hasLength(emittedAtClose));
    expect(tester.takeException(), isNull);
    expect(habits.readAllCalls, 1);
    expect(cubit.state.status, DailyTrackingStatus.loading);
  });
}
