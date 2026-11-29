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
  test('retry recovers after a failed load', () async {
    final habits = FakeHabitRepository(<Habit>[validHabit()]);
    final completions = FakeCompletionRepository();
    completions.readForDateFailure = const ValidationFailure('Bad day.');
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: FakeTodayProvider(DateTime(2026, 1, 5, 12)),
    );
    await cubit.refresh();

    completions.readForDateFailure = null;
    await cubit.refresh();

    expect(cubit.state.status, DailyTrackingStatus.success);
    expect(cubit.state.loadError, isNull);
    expect(completions.readForDateCalls, 2);
  });

  test('derives the displayed date key from local clock fields', () async {
    final clock = FakeTodayProvider(DateTime(2026, 1, 5, 23, 59));
    final completions = FakeCompletionRepository();
    final cubit = dailyCubit(
      habits: FakeHabitRepository(<Habit>[validHabit()]),
      completions: completions,
      clock: clock,
    );

    await cubit.refresh();

    expect(cubit.state.dateKey, completionTestDate);
    expect(completions.readDateKeys.single, completionTestDate);
  });
}
