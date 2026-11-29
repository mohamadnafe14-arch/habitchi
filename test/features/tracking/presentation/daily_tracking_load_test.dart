import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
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

  test('loads scheduled rows for the local date key', () async {
    completions = FakeCompletionRepository([dailyCompletion('habit-1')]);
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: clock,
    );

    await cubit.refresh();

    expect(cubit.state.status, DailyTrackingStatus.success);
    expect(cubit.state.dateKey, completionTestDate);
    expect(cubit.state.items.single.isCompleted, isTrue);
    expect(completions.readDateKeys, <String>[completionTestDate]);
  });

  test('exposes habit repository failure', () async {
    habits.readAllFailure = const ValidationFailure('Unreadable habits.');
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: clock,
    );

    await cubit.refresh();

    expect(cubit.state.status, DailyTrackingStatus.failure);
    expect(cubit.state.loadError, 'Unreadable habits.');
  });

  test('exposes completion repository failure', () async {
    completions.readForDateFailure = const ValidationFailure('Bad day.');
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: clock,
    );

    await cubit.refresh();

    expect(cubit.state.status, DailyTrackingStatus.failure);
    expect(cubit.state.loadError, 'Bad day.');
  });

  test('maps an unexpected habit repository throw', () async {
    habits.readAllError = StateError('boom');
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: clock,
    );

    await cubit.refresh();

    expect(cubit.state.status, DailyTrackingStatus.failure);
    expect(cubit.state.loadError, 'Daily habits could not be loaded.');
  });

  test('failed refresh preserves the last valid rows and date key', () async {
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: clock,
    );
    await cubit.refresh();
    final valid = cubit.state;

    completions.readForDateFailure = const ValidationFailure('Bad day.');
    await cubit.refresh();

    expect(cubit.state.status, DailyTrackingStatus.failure);
    expect(cubit.state.items, valid.items);
    expect(cubit.state.dateKey, valid.dateKey);
    expect(cubit.state.loadError, 'Bad day.');
  });
}
