import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/daily_tracking_test_data.dart';
import '../../../helpers/fake_completion_repository.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';

class _CubitHost extends StatefulWidget {
  const _CubitHost({required this.cubit});

  final DailyTrackingCubit cubit;

  @override
  State<_CubitHost> createState() => _CubitHostState();
}

class _CubitHostState extends State<_CubitHost> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.cubit.start());
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  testWidgets('midnight timer refreshes with the new local date', (
    tester,
  ) async {
    final habits = FakeHabitRepository(<Habit>[validHabit()]);
    final completions = FakeCompletionRepository();
    final clock = FakeTodayProvider(DateTime(2026, 1, 5, 23, 59, 30));
    final cubit = dailyCubit(
      habits: habits,
      completions: completions,
      clock: clock,
    );
    await tester.pumpWidget(MaterialApp(home: _CubitHost(cubit: cubit)));
    await tester.pumpAndSettle();
    expect(cubit.state.dateKey, '2026-01-05');

    clock.setNow(DateTime(2026, 1, 6));
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();

    expect(cubit.state.dateKey, '2026-01-06');
    expect(completions.readDateKeys.last, '2026-01-06');
    expect(cubit.state.items, isEmpty);
    await cubit.close();
  });

  testWidgets('mutation during rollover writes the captured previous date', (
    tester,
  ) async {
    final completions = FakeCompletionRepository();
    final clock = FakeTodayProvider(DateTime(2026, 1, 5, 23, 59, 30));
    final cubit = dailyCubit(
      habits: FakeHabitRepository(<Habit>[validHabit()]),
      completions: completions,
      clock: clock,
    );
    await tester.pumpWidget(MaterialApp(home: _CubitHost(cubit: cubit)));
    await tester.pumpAndSettle();

    final gate = Completer<void>();
    completions.completeGate = gate.future;
    unawaited(cubit.complete('habit-1'));
    await tester.pumpAndSettle();
    expect(cubit.state.isPending('habit-1'), isTrue);

    clock.setNow(DateTime(2026, 1, 6));
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(cubit.state.dateKey, '2026-01-06');
    expect(cubit.state.items, isEmpty);
    expect(cubit.state.isPending('habit-1'), isTrue);

    gate.complete();
    await tester.pumpAndSettle();
    expect(completions.completeDateKeys.single, '2026-01-05');
    expect(completions.readDateKeys.last, '2026-01-06');
    expect(cubit.state.pendingHabitIds, isEmpty);
    await cubit.close();
  });

  testWidgets('close cancels the midnight timer', (tester) async {
    final completions = FakeCompletionRepository();
    final clock = FakeTodayProvider(DateTime(2026, 1, 5, 23, 59, 30));
    final cubit = dailyCubit(
      habits: FakeHabitRepository(<Habit>[validHabit()]),
      completions: completions,
      clock: clock,
    );
    await tester.pumpWidget(MaterialApp(home: _CubitHost(cubit: cubit)));
    await tester.pumpAndSettle();

    await cubit.close();
    clock.setNow(DateTime(2026, 1, 6));
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();

    expect(completions.readDateKeys, hasLength(1));
    expect(cubit.state.dateKey, '2026-01-05');
  });
}
