// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:habitchi/app/bootstrap/app_initializer.dart' as _i214;
import 'package:habitchi/app/theme/theme_mode_cubit.dart' as _i757;
import 'package:habitchi/core/hive/hive_initializer.dart' as _i242;
import 'package:habitchi/features/habits/data/habit_box_store.dart' as _i739;
import 'package:habitchi/features/habits/data/habit_repository.dart' as _i695;
import 'package:habitchi/features/habits/data/habit_repository_impl.dart'
    as _i772;
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart'
    as _i708;
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart'
    as _i176;
import 'package:habitchi/features/onboarding/presentation/onboarding_cubit.dart'
    as _i225;
import 'package:habitchi/features/settings/data/settings_repository.dart'
    as _i1043;
import 'package:habitchi/features/settings/data/settings_repository_impl.dart'
    as _i990;
import 'package:habitchi/features/splash/presentation/splash_cubit.dart'
    as _i319;
import 'package:habitchi/features/tracking/data/completion_box_opener.dart'
    as _i424;
import 'package:habitchi/features/tracking/data/completion_repository.dart'
    as _i687;
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart'
    as _i1013;
import 'package:habitchi/features/tracking/data/completion_writer.dart'
    as _i259;
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart'
    as _i158;
import 'package:habitchi/features/tracking/data/today_provider.dart' as _i313;
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart'
    as _i658;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i242.HiveInitializer>(() => _i242.HiveInitializer());
    gh.lazySingleton<_i739.HabitBoxStore>(() => _i739.HabitBoxStore());
    gh.lazySingleton<_i424.CompletionBoxOpener>(
      () => _i424.CompletionBoxOpener(),
    );
    gh.lazySingleton<_i158.HabitCompletionBoxStore>(
      () => _i158.HabitCompletionBoxStore(gh<_i424.CompletionBoxOpener>()),
    );
    gh.lazySingleton<_i1043.SettingsRepository>(
      () => _i990.SettingsRepositoryImpl(),
    );
    gh.lazySingleton<_i313.TodayProvider>(() => _i313.SystemTodayProvider());
    gh.lazySingleton<_i214.AppInitializer>(
      () => _i214.AppInitializer(gh<_i242.HiveInitializer>()),
    );
    gh.lazySingleton<_i695.HabitRepository>(
      () => _i772.HabitRepositoryImpl(gh<_i739.HabitBoxStore>()),
    );
    gh.lazySingleton<_i259.CompletionWriter>(
      () => _i259.CompletionWriter(
        gh<_i158.HabitCompletionBoxStore>(),
        gh<_i695.HabitRepository>(),
        gh<_i313.TodayProvider>(),
      ),
    );
    gh.lazySingleton<_i687.CompletionRepository>(
      () => _i1013.CompletionRepositoryImpl(gh<_i259.CompletionWriter>()),
    );
    gh.factory<_i757.ThemeModeCubit>(
      () => _i757.ThemeModeCubit(gh<_i1043.SettingsRepository>()),
    );
    gh.factory<_i225.OnboardingCubit>(
      () => _i225.OnboardingCubit(gh<_i1043.SettingsRepository>()),
    );
    gh.factory<_i708.HabitEditorCubit>(
      () => _i708.HabitEditorCubit(gh<_i695.HabitRepository>()),
    );
    gh.factory<_i176.HabitListCubit>(
      () => _i176.HabitListCubit(gh<_i695.HabitRepository>()),
    );
    gh.factory<_i319.SplashCubit>(
      () => _i319.SplashCubit(
        gh<_i214.AppInitializer>(),
        gh<_i1043.SettingsRepository>(),
      ),
    );
    gh.factory<_i658.DailyTrackingCubit>(
      () => _i658.DailyTrackingCubit(
        gh<_i695.HabitRepository>(),
        gh<_i687.CompletionRepository>(),
        gh<_i313.TodayProvider>(),
      ),
    );
    return this;
  }
}
