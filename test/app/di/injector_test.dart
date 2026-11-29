import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:habitchi/features/habits/data/habit_box_store.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/habits/data/habit_repository_impl.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/settings/data/settings_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';
import 'package:habitchi/features/tracking/data/today_provider.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    configureDependencies();
  });

  tearDown(() async => getIt.reset());

  test('registers the Hive bootstrap as a singleton', () {
    expect(getIt<HiveInitializer>(), same(getIt<HiveInitializer>()));
  });

  test('binds the settings repository implementation to its contract', () {
    expect(getIt<SettingsRepository>(), isA<SettingsRepositoryImpl>());
  });

  test('registers the habit box store as a singleton', () {
    expect(getIt<HabitBoxStore>(), same(getIt<HabitBoxStore>()));
  });

  test('binds the habit repository implementation to its contract', () {
    expect(getIt<HabitRepository>(), isA<HabitRepositoryImpl>());
  });

  test('binds the completion repository implementation to its contract', () {
    expect(getIt<CompletionRepository>(), isA<CompletionRepositoryImpl>());
  });

  test('registers completion storage and clock as singletons', () {
    expect(getIt<CompletionBoxOpener>(), same(getIt<CompletionBoxOpener>()));
    expect(
      getIt<HabitCompletionBoxStore>(),
      same(getIt<HabitCompletionBoxStore>()),
    );
    expect(getIt<TodayProvider>(), same(getIt<TodayProvider>()));
  });

  test('creates fresh habit Cubits', () {
    expect(getIt<HabitListCubit>(), isNot(same(getIt<HabitListCubit>())));
    expect(getIt<HabitEditorCubit>(), isNot(same(getIt<HabitEditorCubit>())));
  });

  test('creates a fresh daily tracking Cubit', () {
    expect(
      getIt<DailyTrackingCubit>(),
      isNot(same(getIt<DailyTrackingCubit>())),
    );
  });
}
