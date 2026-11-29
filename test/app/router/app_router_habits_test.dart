import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/app_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/splash_test_harness.dart';

GoRouter _router() {
  final settings = SequenceSettingsRepository(
    AppSettings.initial.copyWith(onboardingComplete: true),
  );
  return AppRouter(
    settings: settings,
    splashBuilder: (context, state) => const Text('splash'),
    onboardingBuilder: (context, state) => const Text('onboarding'),
    homeBuilder: (context, state) => const Text('home'),
    habitScopeBuilder: (context, state, child) =>
        Column(children: <Widget>[const Text('habit scope'), child]),
    habitListBuilder: (context, state) => const Text('habit list'),
    habitCreateBuilder: (context, state) => const Text('new habit form'),
    habitDetailsBuilder: (context, state) =>
        Text('details ${state.pathParameters['id']}'),
    habitEditBuilder: (context, state) =>
        Text('edit ${state.pathParameters['id']}'),
    placeholderBuilder: (context, state) => Text(state.matchedLocation),
  ).create();
}

void main() {
  testWidgets('habit routes render inside the shared habit scope', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.go(RouteNames.habits);
    await tester.pumpAndSettle();
    expect(find.text('habit list'), findsOneWidget);
    expect(find.text('habit scope'), findsOneWidget);

    router.go(RouteNames.habitCreate);
    await tester.pumpAndSettle();
    expect(find.text('new habit form'), findsOneWidget);
    expect(find.text('habit scope'), findsOneWidget);

    router.go(RouteNames.habitDetailsPath('habit-1'));
    await tester.pumpAndSettle();
    expect(find.text('details habit-1'), findsOneWidget);

    router.go(RouteNames.habitEditPath('habit-1'));
    await tester.pumpAndSettle();
    expect(find.text('edit habit-1'), findsOneWidget);
  });

  testWidgets('nested habit routes select the Habits destination', (
    tester,
  ) async {
    final router = _router();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    for (final location in <String>[
      RouteNames.habitCreate,
      RouteNames.habitDetailsPath('habit-1'),
      RouteNames.habitEditPath('habit-1'),
    ]) {
      router.go(location);
      await tester.pumpAndSettle();
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 1, reason: location);
    }
  });
}
