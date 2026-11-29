import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/home/presentation/home_page.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_completion_repository.dart';
import 'fake_habit_repository.dart';
import 'fake_today_provider.dart';
import 'habit_test_data.dart';

final DateTime homeTestNow = DateTime(2026, 1, 5, 9);

class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([AppSettings? initial])
    : _settings = initial ?? AppSettings.initial;

  AppSettings _settings;

  @override
  Future<Result<AppSettings>> read() async =>
      Right<Failure, AppSettings>(_settings);

  @override
  Future<Result<void>> write(AppSettings settings) async {
    _settings = settings;
    return const Right<Failure, void>(null);
  }
}

List<Habit> homeTestHabits() => <Habit>[
  validHabit(id: 'h1', name: 'Read', weekdays: const <int>[1, 3, 5]),
  validHabit(id: 'h2', name: 'Move', weekdays: const <int>[1, 3, 5]),
  validHabit(id: 'off', name: 'Off day', weekdays: const <int>[2, 4]),
];

class DailyHomeHarness {
  DailyHomeHarness({
    List<Habit>? initialHabits,
    List<HabitCompletion>? initialCompletions,
    DateTime? now,
  }) : habits = FakeHabitRepository(initialHabits ?? homeTestHabits()),
       completions = FakeCompletionRepository(
         initialCompletions ?? const <HabitCompletion>[],
       ),
       clock = FakeTodayProvider(now ?? homeTestNow),
       themeCubit = ThemeModeCubit(InMemorySettingsRepository()) {
    cubit = DailyTrackingCubit(habits, completions, clock);
  }

  final FakeHabitRepository habits;
  final FakeCompletionRepository completions;
  final FakeTodayProvider clock;
  final ThemeModeCubit themeCubit;
  late final DailyTrackingCubit cubit;

  void close() {
    cubit.close();
    themeCubit.close();
  }
}

Future<void> pumpDailyHome(
  WidgetTester tester,
  DailyHomeHarness harness, {
  RouteObserver<PageRoute<void>>? routeObserver,
}) async {
  await harness.themeCubit.initialize();
  await tester.pumpWidget(
    MaterialApp(
      navigatorObservers: <NavigatorObserver>[?routeObserver],
      home: BlocProvider<ThemeModeCubit>.value(
        value: harness.themeCubit,
        child: BlocProvider<DailyTrackingCubit>.value(
          value: harness.cubit,
          child: HomePage(routeObserver: routeObserver),
        ),
      ),
    ),
  );
}
