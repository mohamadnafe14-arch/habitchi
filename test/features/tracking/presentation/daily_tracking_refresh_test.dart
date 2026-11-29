import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';

import '../../../helpers/daily_tracking_test_data.dart';
import '../../../helpers/fake_completion_repository.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';

void main() {
  late FakeHabitRepository habits;
  late FakeCompletionRepository completions;
  late DailyTrackingCubit cubit;

  setUp(() async {
    habits = FakeHabitRepository(<Habit>[validHabit()]);
    completions = FakeCompletionRepository();
    cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: FakeTodayProvider(DateTime(2026, 1, 5, 12)),
    );
    await cubit.refresh();
  });

  test('ordinary refresh requests coalesce while one is in flight', () async {
    final gate = Completer<void>();
    habits.readAllGate = gate.future;
    final first = cubit.refresh();
    final second = cubit.refresh();

    expect(habits.readAllCalls, 2);
    gate.complete();
    await Future.wait<void>(<Future<void>>[first, second]);
    expect(habits.readAllCalls, 2);
  });

  test('authoritative refresh starts despite an ordinary refresh', () async {
    final gate = Completer<void>();
    habits.readAllGate = gate.future;
    final ordinary = cubit.refresh();
    habits.readAllGate = null;

    final action = cubit.complete('habit-1');
    await action;
    gate.complete();
    await ordinary;

    expect(habits.readAllCalls, 3);
    expect(cubit.state.items.single.isCompleted, isTrue);
  });

  test('stale ordinary load cannot overwrite newer action state', () async {
    final gate = Completer<void>();
    completions.readForDateGate = gate.future;
    final stale = cubit.refresh();
    completions.readForDateGate = null;

    await habits.create(validHabitInput(name: 'Journal', weekdays: <int>{1}));
    await cubit.complete('habit-1');
    gate.complete();
    await stale;

    expect(cubit.state.items, hasLength(2));
    expect(cubit.state.items.first.isCompleted, isTrue);
    expect(cubit.state.pendingHabitIds, isEmpty);
  });

  test('refresh during a mutation preserves pending state', () async {
    final gate = Completer<void>();
    completions.completeGate = gate.future;
    final action = cubit.complete('habit-1');
    final ordinary = cubit.refresh();

    await ordinary;
    expect(cubit.state.isPending('habit-1'), isTrue);

    gate.complete();
    await action;
    expect(cubit.state.items.single.isCompleted, isTrue);
    expect(cubit.state.pendingHabitIds, isEmpty);
  });
}
