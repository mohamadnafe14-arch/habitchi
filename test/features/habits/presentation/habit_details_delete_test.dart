import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_details_page.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_test_data.dart';

GoRouter _router(HabitListCubit cubit) {
  return GoRouter(
    initialLocation: '/habits/habit-1',
    routes: <RouteBase>[
      GoRoute(
        path: '/habits',
        builder: (context, state) => const Text('habits'),
      ),
      GoRoute(
        path: '/habits/:id',
        builder: (context, state) => BlocProvider.value(
          value: cubit,
          child: HabitDetailsPage(id: state.pathParameters['id']!),
        ),
      ),
    ],
  );
}

void main() {
  testWidgets('cancel keeps the habit', (tester) async {
    final repository = FakeHabitRepository(<Habit>[validHabit()]);
    final cubit = HabitListCubit(repository);
    await cubit.load();
    final router = _router(cubit);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(repository.deleteCalls, 0);
    expect(router.state.uri.path, '/habits/habit-1');
    expect(cubit.state.habits, hasLength(1));
  });

  testWidgets('confirm deletes and returns to the list', (tester) async {
    final repository = FakeHabitRepository(<Habit>[validHabit()]);
    final cubit = HabitListCubit(repository);
    await cubit.load();
    final router = _router(cubit);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(repository.deleteCalls, 1);
    expect(cubit.state.habits, isEmpty);
    expect(router.state.uri.path, '/habits');
  });

  testWidgets('delete failure stays on details', (tester) async {
    final repository = FakeHabitRepository(<Habit>[validHabit()]);
    repository.deleteFailure = const ValidationFailure('Cannot delete.');
    final cubit = HabitListCubit(repository);
    await cubit.load();
    final router = _router(cubit);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(repository.deleteCalls, 1);
    expect(router.state.uri.path, '/habits/habit-1');
    expect(find.text('Cannot delete.'), findsOneWidget);
  });

  testWidgets('delete shows progress and ignores repeat taps', (tester) async {
    final gate = Completer<void>();
    final repository = FakeHabitRepository([validHabit()])
      ..deleteGate = gate.future;
    final cubit = HabitListCubit(repository);
    await cubit.load();
    final router = _router(cubit);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widgetList<IconButton>(find.byType(IconButton)).last.onPressed,
      isNull,
    );

    gate.complete();
    await tester.pumpAndSettle();
    expect(repository.deleteCalls, 1);
    expect(router.state.uri.path, '/habits');
  });
}
