import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';

import '../../../helpers/completion_test_data.dart';
import '../../../helpers/daily_tracking_test_data.dart';
import '../../../helpers/fake_completion_repository.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';

void main() {
  late FakeHabitRepository habits;
  late FakeCompletionRepository completions;
  late FakeTodayProvider clock;

  setUp(() {
    habits = FakeHabitRepository(<Habit>[validHabit()]);
    completions = FakeCompletionRepository();
    clock = FakeTodayProvider(DateTime(2026, 1, 5, 12));
  });

  Future<DailyTrackingCubit> loadedCubit() async {
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: clock,
    );
    await cubit.refresh();
    return cubit;
  }

  test('complete marks the row done from authoritative data', () async {
    final cubit = await loadedCubit();
    final gate = Completer<void>();
    completions.completeGate = gate.future;

    final action = cubit.complete('habit-1');
    expect(cubit.state.isPending('habit-1'), isTrue);
    gate.complete();
    await action;

    expect(completions.completeDateKeys.single, completionTestDate);
    expect(cubit.state.items.single.isCompleted, isTrue);
    expect(cubit.state.pendingHabitIds, isEmpty);
  });

  test('undo clears the row from authoritative data', () async {
    completions = FakeCompletionRepository([dailyCompletion('habit-1')]);
    final cubit = await loadedCubit();

    await cubit.undo('habit-1');

    expect(completions.undoDateKeys.single, completionTestDate);
    expect(cubit.state.items.single.isCompleted, isFalse);
    expect(cubit.state.pendingHabitIds, isEmpty);
  });

  test('mutation uses the displayed date key across midnight', () async {
    final cubit = await loadedCubit();
    clock.setNow(DateTime(2026, 1, 6, 0, 1));

    await cubit.complete('habit-1');

    expect(completions.completeDateKeys.single, completionTestDate);
    expect(completions.readDateKeys.last, '2026-01-06');
    expect(cubit.state.dateKey, '2026-01-06');
  });

  test('duplicate action for a pending habit is ignored', () async {
    final cubit = await loadedCubit();
    final gate = Completer<void>();
    completions.completeGate = gate.future;

    final first = cubit.complete('habit-1');
    final second = cubit.complete('habit-1');
    expect(cubit.state.pendingHabitIds, <String>{'habit-1'});
    gate.complete();
    await Future.wait<void>(<Future<void>>[first, second]);

    expect(completions.completeCalls, 1);
    expect(cubit.state.pendingHabitIds, isEmpty);
  });

  test('successful action clears a previous action error', () async {
    final cubit = await loadedCubit();
    completions.completeFailure = const ValidationFailure('Write failed.');
    await cubit.complete('habit-1');
    expect(cubit.state.actionError, 'Write failed.');

    completions.completeFailure = null;
    await cubit.complete('habit-1');
    expect(cubit.state.actionError, isNull);
    expect(cubit.state.status, DailyTrackingStatus.success);
  });
}
