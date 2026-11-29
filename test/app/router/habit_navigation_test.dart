import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/app_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_details_page.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_page.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_habit_repository.dart';
import '../../helpers/habit_test_data.dart';
import '../../helpers/splash_test_harness.dart';

GoRouter _router(HabitListCubit cubit) {
  return AppRouter(
    settings: SequenceSettingsRepository(
      AppSettings.initial.copyWith(onboardingComplete: true),
    ),
    splashBuilder: (context, state) => const Text('splash'),
    onboardingBuilder: (context, state) => const Text('onboarding'),
    homeBuilder: (context, state) => const Text('home'),
    habitScopeBuilder: (context, state, child) => child,
    habitListBuilder: (context, state) =>
        BlocProvider.value(value: cubit, child: const HabitListPage()),
    habitCreateBuilder: (context, state) => const Text('new habit'),
    habitDetailsBuilder: (context, state) => BlocProvider.value(
      value: cubit,
      child: HabitDetailsPage(id: state.pathParameters['id']!),
    ),
    habitEditBuilder: (context, state) => const Text('edit habit'),
    placeholderBuilder: (context, state) => Text(state.matchedLocation),
  ).create();
}

void main() {
  testWidgets('list tiles push details and pop back to the list', (
    tester,
  ) async {
    final cubit = HabitListCubit(FakeHabitRepository(<Habit>[validHabit()]));
    await cubit.load();
    final router = _router(cubit);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go(RouteNames.habits);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Read'));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, RouteNames.habitDetailsPath('habit-1'));
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, RouteNames.habits);
  });

  testWidgets('add button pushes create and pop returns to the list', (
    tester,
  ) async {
    final cubit = HabitListCubit(FakeHabitRepository());
    final router = _router(cubit);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go(RouteNames.habits);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, RouteNames.habitCreate);
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, RouteNames.habits);
  });

  testWidgets('details edit action pushes a poppable edit route', (
    tester,
  ) async {
    final cubit = HabitListCubit(FakeHabitRepository(<Habit>[validHabit()]));
    await cubit.load();
    final router = _router(cubit);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go(RouteNames.habitDetailsPath('habit-1'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(router.state.uri.path, RouteNames.habitEditPath('habit-1'));
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, RouteNames.habitDetailsPath('habit-1'));
  });
}
