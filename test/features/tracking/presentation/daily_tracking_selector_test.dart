import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_selector.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';

import '../../../helpers/completion_test_data.dart';
import '../../../helpers/daily_tracking_test_data.dart';
import '../../../helpers/habit_test_data.dart';

void main() {
  test('filters scheduled habits and joins completions by habit id', () {
    final habits = <Habit>[
      validHabit(id: 'h1'),
      validHabit(id: 'off', weekdays: const <int>[2, 4]),
      validHabit(id: 'h3', weekdays: const <int>[1]),
      validHabit(id: 'h4', weekdays: const <int>[1]),
    ];
    final completions = <HabitCompletion>[
      dailyCompletion('orphan'),
      dailyCompletion('h3'),
      dailyCompletion('h1'),
    ];

    final items = buildDailyItems(
      habits: habits,
      completions: completions,
      dateKey: completionTestDate,
    );

    expect(items.map((item) => item.habit.id), <String>['h1', 'h3', 'h4']);
    expect(items.map((item) => item.isCompleted), <bool>[true, true, false]);
  });

  test('ignores completions for deleted or unscheduled habits', () {
    final items = buildDailyItems(
      habits: <Habit>[validHabit(id: 'h1')],
      completions: <HabitCompletion>[
        dailyCompletion('deleted'),
        dailyCompletion('off'),
      ],
      dateKey: completionTestDate,
    );

    expect(items.single.isCompleted, isFalse);
  });

  test(
    'returns no rows and zero derived progress when nothing is scheduled',
    () {
      final items = buildDailyItems(
        habits: <Habit>[
          validHabit(weekdays: const <int>[2, 4]),
        ],
        completions: const <HabitCompletion>[],
        dateKey: completionTestDate,
      );
      final state = DailyTrackingState(items: items);

      expect(items, isEmpty);
      expect(state.scheduledCount, 0);
      expect(state.completedCount, 0);
    },
  );

  test('derives progress from rows without stored counters', () {
    final items = buildDailyItems(
      habits: <Habit>[
        validHabit(id: 'h1'),
        validHabit(id: 'h3', weekdays: const <int>[1]),
      ],
      completions: <HabitCompletion>[dailyCompletion('h1')],
      dateKey: completionTestDate,
    );
    final state = DailyTrackingState(items: items);

    expect(state.scheduledCount, 2);
    expect(state.completedCount, 1);
  });
}
