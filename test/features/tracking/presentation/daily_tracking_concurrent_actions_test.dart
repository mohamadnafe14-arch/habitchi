import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit.dart';

import '../../../helpers/completion_test_data.dart';
import '../../../helpers/daily_tracking_test_data.dart';
import '../../../helpers/fake_completion_repository.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';

void main() {
  test('different-habit actions keep independent pending state', () async {
    final completions = FakeCompletionRepository();
    final firstGate = Completer<void>();
    final secondGate = Completer<void>();
    completions.completeGatesByHabit['h1'] = firstGate.future;
    completions.completeGatesByHabit['h2'] = secondGate.future;
    final cubit = dailyCubit(
      habits: FakeHabitRepository(<Habit>[
        validHabit(id: 'h1'),
        validHabit(id: 'h2', name: 'Journal'),
      ]),
      completions: completions,
      clock: FakeTodayProvider(DateTime(2026, 1, 5, 12)),
    );
    await cubit.refresh();

    final first = cubit.complete('h1');
    final second = cubit.complete('h2');
    expect(cubit.state.pendingHabitIds, <String>{'h1', 'h2'});

    secondGate.complete();
    await second;
    expect(cubit.state.isPending('h2'), isFalse);
    expect(cubit.state.isPending('h1'), isTrue);
    expect(cubit.state.items.map((item) => item.isCompleted), <bool>[
      false,
      true,
    ]);

    firstGate.complete();
    await first;
    expect(cubit.state.pendingHabitIds, isEmpty);
    expect(cubit.state.items.map((item) => item.isCompleted), <bool>[
      true,
      true,
    ]);
    expect(completions.completeCalls, 2);
    expect(completions.completeDateKeys, everyElement(completionTestDate));
  });
}
