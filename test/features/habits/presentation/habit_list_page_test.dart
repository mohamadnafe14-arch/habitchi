import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_page.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_test_data.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows an empty state and add action', (tester) async {
    final cubit = HabitListCubit(FakeHabitRepository());

    await pumpTestApp(
      tester,
      BlocProvider.value(value: cubit, child: const HabitListPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('No habits yet. Add your first one.'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('shows stored habit names', (tester) async {
    final cubit = HabitListCubit(
      FakeHabitRepository(<Habit>[validHabit(name: 'Read')]),
    );

    await pumpTestApp(
      tester,
      BlocProvider.value(value: cubit, child: const HabitListPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
  });

  testWidgets('shows a retryable failure state', (tester) async {
    final repository = FakeHabitRepository()
      ..readAllFailure = const ValidationFailure('Unreadable habits.');
    final cubit = HabitListCubit(repository);

    await pumpTestApp(
      tester,
      BlocProvider.value(value: cubit, child: const HabitListPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unreadable habits.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('tapping Retry performs a new read', (tester) async {
    final repository = FakeHabitRepository()
      ..readAllFailure = const ValidationFailure('Unreadable habits.');
    final cubit = HabitListCubit(repository);

    await pumpTestApp(
      tester,
      BlocProvider.value(value: cubit, child: const HabitListPage()),
    );
    await tester.pumpAndSettle();
    repository.readAllFailure = null;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.readAllCalls, 2);
    expect(find.text('No habits yet. Add your first one.'), findsOneWidget);
  });
}
