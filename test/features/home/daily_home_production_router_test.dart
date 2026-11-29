import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/app.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/app/router/app_route_observer.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app_test_harness.dart';
import '../../helpers/daily_home_production_harness.dart';
import '../../helpers/daily_home_test_harness.dart';
import '../../helpers/fake_completion_repository.dart';
import '../../helpers/fake_habit_repository.dart';
import '../../helpers/fake_today_provider.dart';

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('production router and Home use the same route observer', (
    tester,
  ) async {
    final completions = FakeCompletionRepository();
    final created = await configureDailyHomeProduction(
      habits: FakeHabitRepository(homeTestHabits()),
      completions: completions,
      clock: FakeTodayProvider(homeTestNow),
    );

    await tester.pumpWidget(const HabitchiApp());
    await settleSplash(tester);

    final homeElement = tester.element(
      find.byKey(const Key('daily-date-label')),
    );
    final router = GoRouter.maybeOf(homeElement);
    expect(router, isNotNull);
    expect(router!.observers, contains(same(appRouteObserver)));

    final route = ModalRoute.of(homeElement) as PageRoute<void>;
    expect(appRouteObserver.debugObservingRoute(route), isTrue);
    expect(created, hasLength(1));
    expect(created.single.startCalls, 1);
    expect(created.single.resumeCalls, 0);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Habits'));
    await tester.pumpAndSettle();
    expect(created, hasLength(1));

    await tester.tap(find.widgetWithText(NavigationDestination, 'Home'));
    await tester.pumpAndSettle();

    // Production uses context.go over a plain ShellRoute: Home is removed and
    // recreated, so start() is the contract and didPopNext() is not expected.
    expect(created, hasLength(1));
    expect(created.single.startCalls, 2);
    expect(created.single.resumeCalls, 0);
    expect(completions.readForDateCalls, 2);
  });
}
