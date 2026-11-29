import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/constants/type_ids.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/hive/hive_initializer.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';

/// Runs Hive startup once; failed attempts remain retryable.
@lazySingleton
class AppInitializer {
  AppInitializer(this._hive);

  final HiveInitializer _hive;
  Future<Result<void>>? _initialization;

  Future<Result<void>> init() async {
    final pending = _initialization;
    if (pending != null) {
      final result = await pending;
      if (result.isLeft()) _initialization = null;
      return result;
    }
    final started = _initialize();
    _initialization = started;
    final result = await started;
    if (result.isLeft()) _initialization = null;
    return result;
  }

  Future<Result<void>> _initialize() async {
    final hiveResult = await _hive.initFlutter();
    final hiveFailure = hiveResult.fold<Failure?>((left) => left, (_) => null);
    if (hiveFailure != null) return Left<Failure, void>(hiveFailure);

    final adapterFailure = _registerAdapters().fold<Failure?>(
      (left) => left,
      (_) => null,
    );
    if (adapterFailure != null) return Left<Failure, void>(adapterFailure);

    return const Right<Failure, void>(null);
  }

  Result<void> _registerAdapters() {
    try {
      if (!Hive.isAdapterRegistered(TypeIds.appSettings)) {
        Hive.registerAdapter(AppSettingsAdapter());
      }
      if (!Hive.isAdapterRegistered(TypeIds.habit)) {
        Hive.registerAdapter(HabitAdapter());
      }
      if (!Hive.isAdapterRegistered(TypeIds.habitCompletion)) {
        Hive.registerAdapter(HabitCompletionAdapter());
      }
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(
        StorageFailure(
          'Local adapters could not be registered.',
          operation: 'registerAdapters',
          cause: error,
        ),
      );
    }
  }
}
