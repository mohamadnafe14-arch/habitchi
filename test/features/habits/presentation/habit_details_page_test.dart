import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_details_page.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_test_data.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the selected habit and its schedule', (tester) async {
    final repository = FakeHabitRepository(<Habit>[validHabit()]);
    final cubit = HabitListCubit(repository);
    await cubit.load();

    await pumpTestApp(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const HabitDetailsPage(id: 'habit-1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Category: Learning'), findsOneWidget);
    expect(find.text('Schedule: Mon, Wed, Fri'), findsOneWidget);
  });

  testWidgets('shows a missing state for an unknown id', (tester) async {
    final cubit = HabitListCubit(FakeHabitRepository(<Habit>[]));
    await cubit.load();

    await pumpTestApp(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const HabitDetailsPage(id: 'missing'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('This habit no longer exists.'), findsOneWidget);
  });
}
