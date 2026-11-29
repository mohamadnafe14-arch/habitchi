import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_test_harness.dart';
import '../../helpers/daily_home_production_harness.dart';
import '../../helpers/daily_home_test_harness.dart';
import '../../helpers/fake_completion_repository.dart';
import '../../helpers/fake_habit_repository.dart';
import '../../helpers/fake_today_provider.dart';

void main() {
  tearDown(() async => getIt.reset());

  Future<void> pumpProductionApp(WidgetTester tester) async {
    await tester.pumpWidget(const HabitchiApp());
    await settleSplash(tester);
  }

  Future<void> navigateAwayAndBack(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(NavigationDestination, 'Habits'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('daily-action-h1')), findsNothing);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a completion that lands after Home remount is displayed', (
    tester,
  ) async {
    final gate = Completer<void>();
    final completions = FakeCompletionRepository();
    completions.completeGatesByHabit['h1'] = gate.future;
    await configureDailyHomeProduction(
      habits: FakeHabitRepository(homeTestHabits()),
      completions: completions,
      clock: FakeTodayProvider(homeTestNow),
    );

    await pumpProductionApp(tester);
    expect(find.text('0 of 2 complete'), findsOneWidget);

    await tester.tap(find.byKey(const Key('daily-action-h1')));
    await tester.pump();
    await navigateAwayAndBack(tester);

    expect(find.text('0 of 2 complete'), findsOneWidget);
    expect(completions.completeCalls, 1);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('1 of 2 complete'), findsOneWidget);
    expect(find.byKey(const Key('daily-action-h1')), findsOneWidget);
  });

  testWidgets('a write failure during Home disposal is still reported', (
    tester,
  ) async {
    final gate = Completer<void>();
    final completions = FakeCompletionRepository()
      ..completeGatesByHabit['h1'] = gate.future
      ..completeFailure = const StorageFailure('Completion was not saved.');
    await configureDailyHomeProduction(
      habits: FakeHabitRepository(homeTestHabits()),
      completions: completions,
      clock: FakeTodayProvider(homeTestNow),
    );

    await pumpProductionApp(tester);
    await tester.tap(find.byKey(const Key('daily-action-h1')));
    await tester.pump();
    await navigateAwayAndBack(tester);

    expect(find.text('0 of 2 complete'), findsOneWidget);
    expect(find.byKey(const Key('daily-action-error')), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('daily-action-error')), findsOneWidget);
    expect(find.text('Completion was not saved.'), findsOneWidget);
    expect(find.text('0 of 2 complete'), findsOneWidget);
  });
}
