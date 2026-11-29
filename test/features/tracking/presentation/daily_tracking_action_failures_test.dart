import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';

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

  test('mutation failure preserves rows and allows retry', () async {
    final cubit = await loadedCubit();
    final valid = cubit.state;
    completions.completeFailure = const ValidationFailure('Write failed.');

    await cubit.complete('habit-1');

    expect(cubit.state.items, valid.items);
    expect(cubit.state.actionError, 'Write failed.');
    expect(cubit.state.loadError, isNull);
    expect(cubit.state.pendingHabitIds, isEmpty);
    expect(completions.readForDateCalls, 1);

    completions.completeFailure = null;
    await cubit.complete('habit-1');
    expect(cubit.state.items.single.isCompleted, isTrue);
  });

  test(
    'successful mutation with failed refresh reports only loadError',
    () async {
      final cubit = await loadedCubit();
      final valid = cubit.state;
      completions.readForDateFailure = const ValidationFailure('Read failed.');

      await cubit.complete('habit-1');

      expect(cubit.state.status, DailyTrackingStatus.failure);
      expect(cubit.state.loadError, 'Read failed.');
      expect(cubit.state.actionError, isNull);
      expect(cubit.state.items, valid.items);
      expect(cubit.state.dateKey, valid.dateKey);
      expect(cubit.state.pendingHabitIds, isEmpty);
    },
  );

  test('later retry reconciles with persisted completion', () async {
    final cubit = await loadedCubit();
    completions.readForDateFailure = const ValidationFailure('Read failed.');
    await cubit.complete('habit-1');
    expect(cubit.state.items.single.isCompleted, isFalse);

    completions.readForDateFailure = null;
    await cubit.refresh();

    expect(cubit.state.status, DailyTrackingStatus.success);
    expect(cubit.state.loadError, isNull);
    expect(cubit.state.items.single.isCompleted, isTrue);
  });

  test(
    'unexpected mutation error clears pending and exposes actionError',
    () async {
      final cubit = await loadedCubit();
      completions.completeError = StateError('boom');

      await cubit.complete('habit-1');

      expect(cubit.state.actionError, 'Habit completion could not be updated.');
      expect(cubit.state.pendingHabitIds, isEmpty);
      expect(cubit.state.items.single.isCompleted, isFalse);
    },
  );

  test('undo failure preserves the completed row', () async {
    completions = FakeCompletionRepository([dailyCompletion('habit-1')]);
    final cubit = await loadedCubit();
    completions.undoFailure = const ValidationFailure('Undo failed.');

    await cubit.undo('habit-1');

    expect(cubit.state.items.single.isCompleted, isTrue);
    expect(cubit.state.actionError, 'Undo failed.');
    expect(cubit.state.pendingHabitIds, isEmpty);
  });
}
