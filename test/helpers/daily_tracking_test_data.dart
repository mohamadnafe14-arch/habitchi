import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/today_provider.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';

import 'completion_test_data.dart';

DailyTrackingCubit dailyCubit({
  required HabitRepository habits,
  required CompletionRepository completions,
  required TodayProvider clock,
}) {
  return DailyTrackingCubit(habits, completions, clock);
}

HabitCompletion dailyCompletion(
  String habitId, [
  String dateKey = completionTestDate,
]) {
  return HabitCompletion(
    id: 'completion-$habitId-$dateKey',
    habitId: habitId,
    dateKey: dateKey,
    completedAtMillis: 0,
  );
}
