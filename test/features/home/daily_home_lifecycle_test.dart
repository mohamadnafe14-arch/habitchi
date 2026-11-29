import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/daily_home_test_harness.dart';

void sendLifecycle(WidgetTester tester, AppLifecycleState state) {
  tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/lifecycle',
    ByteData.sublistView(Uint8List.fromList(utf8.encode(state.toString()))),
    (_) {},
  );
}

void main() {
  testWidgets('resume after midnight catches up to the current local day', (
    tester,
  ) async {
    final harness = DailyHomeHarness();
    addTearDown(harness.close);

    await pumpDailyHome(tester, harness);
    await tester.pumpAndSettle();
    final initialCalls = harness.habits.readAllCalls;

    harness.clock.setNow(DateTime(2026, 1, 6, 9));
    sendLifecycle(tester, AppLifecycleState.paused);
    await tester.pumpAndSettle();
    expect(harness.habits.readAllCalls, initialCalls);

    sendLifecycle(tester, AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(harness.habits.readAllCalls, initialCalls + 1);
    expect(find.text('Tuesday, January 6, 2026'), findsOneWidget);
    expect(find.text('Off day'), findsOneWidget);
    expect(find.text('Read'), findsNothing);
  });

  testWidgets('returning to Home refreshes through the route observer', (
    tester,
  ) async {
    final observer = RouteObserver<PageRoute<void>>();
    final harness = DailyHomeHarness();
    addTearDown(harness.close);

    await pumpDailyHome(tester, harness, routeObserver: observer);
    await tester.pumpAndSettle();
    final initialCalls = harness.habits.readAllCalls;

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Away')),
      ),
    );
    await tester.pumpAndSettle();
    expect(harness.habits.readAllCalls, initialCalls);

    navigator.pop();
    await tester.pumpAndSettle();

    expect(harness.habits.readAllCalls, initialCalls + 1);
    expect(find.byKey(const Key('daily-habit-h1')), findsOneWidget);
  });
}
