import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/app/router/app_router.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/home/presentation/home_page.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_cubit.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_page.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/splash/presentation/splash_cubit.dart';
import 'package:habitchi/features/splash/presentation/splash_page.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_completion_repository.dart';
import 'fake_habit_repository.dart';
import 'fake_today_provider.dart';

class SequenceSettingsRepository implements SettingsRepository {
  SequenceSettingsRepository(this._stored, [this.results = const []]);

  AppSettings _stored;
  final List<Result<AppSettings>> results;
  int readCount = 0;

  @override
  Future<Result<AppSettings>> read() async {
    final index = readCount++;
    if (index >= results.length) {
      return Right<Failure, AppSettings>(_stored);
    }
    return results[index].fold(
      (failure) => Left<Failure, AppSettings>(failure),
      (settings) {
        _stored = settings;
        return Right<Failure, AppSettings>(settings);
      },
    );
  }

  @override
  Future<Result<void>> write(AppSettings settings) async {
    _stored = settings;
    return const Right<Failure, void>(null);
  }
}

Widget buildSplashFlowApp({
  required AppInitializer initializer,
  required SettingsRepository settings,
}) {
  final splashCubit = SplashCubit(initializer, settings);
  final router = AppRouter(
    settings: settings,
    splashBuilder: (context, state) => BlocProvider<SplashCubit>.value(
      value: splashCubit,
      child: const SplashPage(),
    ),
    onboardingBuilder: (context, state) => BlocProvider(
      create: (_) => OnboardingCubit(settings),
      child: const OnboardingPage(),
    ),
    homeBuilder: (context, state) => BlocProvider(
      create: (_) => ThemeModeCubit(settings)..initialize(),
      child: BlocProvider(
        create: (_) => DailyTrackingCubit(
          FakeHabitRepository(),
          FakeCompletionRepository(),
          FakeTodayProvider(DateTime(2026, 1, 5, 9)),
        ),
        child: const HomePage(),
      ),
    ),
    habitScopeBuilder: (context, state, child) => child,
    habitListBuilder: (context, state) => const Text('habits'),
    habitCreateBuilder: (context, state) => const Text('new habit'),
    habitDetailsBuilder: (context, state) => const Text('habit details'),
    habitEditBuilder: (context, state) => const Text('edit habit'),
    placeholderBuilder: (context, state) => Text(state.matchedLocation),
  ).create();
  return MaterialApp.router(title: 'Habitchi', routerConfig: router);
}
