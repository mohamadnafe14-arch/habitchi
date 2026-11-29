import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/daily_home_test_harness.dart';

void main() {
  testWidgets('load error offers retry and recovers without a rebuild', (
    tester,
  ) async {
    final harness = DailyHomeHarness();
    addTearDown(harness.close);
    harness.habits.readAllFailure = const StorageFailure(
      'Habits could not be read.',
      operation: 'readAll',
    );

    await pumpDailyHome(tester, harness);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('daily-load-error')), findsOneWidget);
    expect(find.text('Habits could not be read.'), findsOneWidget);

    harness.habits.readAllFailure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(harness.habits.readAllCalls, 2);
    expect(find.byKey(const Key('daily-load-error')), findsNothing);
    expect(find.text('0 of 2 complete'), findsOneWidget);
  });

  testWidgets('write failure shows an action error and keeps valid rows', (
    tester,
  ) async {
    final harness = DailyHomeHarness();
    addTearDown(harness.close);
    harness.completions.completeFailure = const StorageFailure(
      'Completion could not be saved.',
    );

    await pumpDailyHome(tester, harness);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('daily-action-h1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('daily-action-error')), findsOneWidget);
    expect(find.text('Completion could not be saved.'), findsOneWidget);
    expect(find.text('0 of 2 complete'), findsOneWidget);
    expect(find.byKey(const Key('daily-habit-h2')), findsOneWidget);
  });

  testWidgets('failed reconciliation is shown as a refresh error only', (
    tester,
  ) async {
    final harness = DailyHomeHarness();
    addTearDown(harness.close);

    await pumpDailyHome(tester, harness);
    await tester.pumpAndSettle();
    harness.habits.readAllFailure = const StorageFailure(
      'Today’s list could not be refreshed.',
      operation: 'readAll',
    );

    await tester.tap(find.byKey(const Key('daily-action-h1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('daily-action-error')), findsNothing);
    expect(find.text('Could not update this habit'), findsNothing);
    expect(find.byKey(const Key('daily-load-error')), findsOneWidget);
    expect(find.text('Today’s list could not be refreshed.'), findsOneWidget);
  });
}
