import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';

import '../../../helpers/daily_home_test_harness.dart';
import '../../../helpers/fake_completion_repository.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';

void main() {
  test('a newer generation invalidates the coalesced ordinary load', () async {
    final habits = FakeHabitRepository(homeTestHabits());
    final completions = FakeCompletionRepository();
    final cubit = DailyTrackingCubit(
      habits,
      completions,
      FakeTodayProvider(homeTestNow),
    );
    addTearDown(cubit.close);
    await cubit.start();

    final ordinaryGate = Completer<void>();
    final authoritativeGate = Completer<void>();
    final resumeGate = Completer<void>();

    habits.readAllGate = ordinaryGate.future;
    final ordinary = cubit.refresh();

    habits.readAllGate = authoritativeGate.future;
    final mutation = cubit.complete('h1');
    while (habits.readAllCalls < 3) {
      await Future<void>.delayed(Duration.zero);
    }

    habits.readAllGate = resumeGate.future;
    final resume = cubit.resume();

    expect(identical(resume, ordinary), isFalse);
    expect(habits.readAllCalls, 4);

    ordinaryGate.complete();
    authoritativeGate.complete();
    resumeGate.complete();
    await Future.wait<void>(<Future<void>>[ordinary, mutation, resume]);

    expect(cubit.state.dateKey, '2026-01-05');
    expect(
      cubit.state.items.firstWhere((item) => item.habit.id == 'h1').isCompleted,
      isTrue,
    );
  });
}
