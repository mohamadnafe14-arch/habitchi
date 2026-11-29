import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/app_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/features/home/presentation/home_page.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/daily_home_test_harness.dart';

void main() {
  testWidgets('GoRouter return to Home triggers a fresh cubit load', (
    tester,
  ) async {
    final observer = RouteObserver<PageRoute<void>>();
    final harness = DailyHomeHarness();
    addTearDown(harness.close);
    await harness.themeCubit.initialize();

    final GoRouter router = AppRouter(
      settings: InMemorySettingsRepository(
        AppSettings.initial.copyWith(onboardingComplete: true),
      ),
      splashBuilder: (context, state) => const Text('splash'),
      onboardingBuilder: (context, state) => const Text('onboarding'),
      homeBuilder: (context, state) => BlocProvider.value(
        value: harness.themeCubit,
        child: BlocProvider.value(
          value: harness.cubit,
          child: HomePage(routeObserver: observer),
        ),
      ),
      habitScopeBuilder: (context, state, child) => child,
      habitListBuilder: (context, state) => const Text('Habits screen'),
      habitCreateBuilder: (context, state) => const Text('new habit'),
      habitDetailsBuilder: (context, state) => const Text('habit details'),
      habitEditBuilder: (context, state) => const Text('edit habit'),
      placeholderBuilder: (context, state) => Text(state.matchedLocation),
      observers: <NavigatorObserver>[observer],
    ).create();

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    final initialCalls = harness.habits.readAllCalls;

    router.go(RouteNames.habits);
    await tester.pumpAndSettle();
    expect(find.text('Habits screen'), findsOneWidget);
    expect(harness.habits.readAllCalls, initialCalls);

    router.go(RouteNames.home);
    await tester.pumpAndSettle();

    expect(harness.habits.readAllCalls, initialCalls + 1);
    expect(find.text('Welcome to Habitchi'), findsOneWidget);
  });
}
