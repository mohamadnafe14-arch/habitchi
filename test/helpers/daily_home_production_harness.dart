import 'package:habitchi/app/bootstrap/app_initializer.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/today_provider.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';

import 'app_test_harness.dart';
import 'daily_home_test_harness.dart';
import 'recording_daily_tracking_cubit.dart';

/// Configures the real app DI graph with deterministic feature dependencies.
Future<List<RecordingDailyTrackingCubit>> configureDailyHomeProduction({
  required HabitRepository habits,
  required CompletionRepository completions,
  required TodayProvider clock,
  AppSettings settings = const AppSettings(
    onboardingComplete: true,
    themeModeIndex: 0,
  ),
}) async {
  await getIt.reset();
  configureDependencies();

  await getIt.unregister<AppInitializer>();
  getIt.registerSingleton<AppInitializer>(PassingAppInitializer());
  await getIt.unregister<SettingsRepository>();
  getIt.registerSingleton<SettingsRepository>(
    InMemorySettingsRepository(settings),
  );
  await getIt.unregister<HabitRepository>();
  getIt.registerSingleton<HabitRepository>(habits);
  await getIt.unregister<CompletionRepository>();
  getIt.registerSingleton<CompletionRepository>(completions);
  await getIt.unregister<TodayProvider>();
  getIt.registerSingleton<TodayProvider>(clock);

  final created = <RecordingDailyTrackingCubit>[];
  await getIt.unregister<DailyTrackingCubit>();
  getIt.registerFactory<DailyTrackingCubit>(() {
    final cubit = RecordingDailyTrackingCubit(
      getIt<HabitRepository>(),
      getIt<CompletionRepository>(),
      getIt<TodayProvider>(),
    );
    created.add(cubit);
    return cubit;
  });
  return created;
}
