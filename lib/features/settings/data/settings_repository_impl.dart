import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/settings/data/app_settings.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';

/// Owns the typed settings box; Hive lifecycle stays in core.
@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  /// Injects an already-open box without requiring platform initialization.
  @visibleForTesting
  void useBoxForTesting(Box<AppSettings> box) => _box = box;

  Box<AppSettings>? _box;

  @override
  Future<Result<AppSettings>> read() async {
    final opened = await _openBox();
    return opened.fold((failure) => Left<Failure, AppSettings>(failure), (box) {
      try {
        final stored = box.get(HiveBoxNames.settings);
        if (stored == null) {
          return Right<Failure, AppSettings>(AppSettings.initial);
        }
        final validation = _validate(stored);
        if (validation != null) {
          return Left<Failure, AppSettings>(validation);
        }
        return Right<Failure, AppSettings>(stored);
      } catch (error) {
        return Left<Failure, AppSettings>(
          StorageFailure(
            'Settings could not be read.',
            operation: 'read',
            cause: error,
          ),
        );
      }
    });
  }

  @override
  Future<Result<void>> write(AppSettings settings) async {
    final opened = await _openBox();
    return opened.fold((failure) async => Left<Failure, void>(failure), (
      box,
    ) async {
      try {
        await box.put(HiveBoxNames.settings, settings);
        return const Right<Failure, void>(null);
      } catch (error) {
        return Left<Failure, void>(
          StorageFailure(
            'Settings could not be saved.',
            operation: 'write',
            cause: error,
          ),
        );
      }
    });
  }

  Future<Result<Box<AppSettings>>> _openBox() async {
    final cached = _box;
    if (cached != null && cached.isOpen) {
      return Right<Failure, Box<AppSettings>>(cached);
    }
    try {
      final box = await Hive.openBox<AppSettings>(HiveBoxNames.settings);
      _box = box;
      return Right<Failure, Box<AppSettings>>(box);
    } catch (error) {
      return Left<Failure, Box<AppSettings>>(
        StorageFailure(
          'Settings storage could not be opened.',
          operation: 'openBox',
          cause: error,
        ),
      );
    }
  }

  Failure? _validate(AppSettings settings) {
    if (settings.themeModeIndex < 0 || settings.themeModeIndex > 2) {
      return const ValidationFailure('The stored theme mode is invalid.');
    }
    if (settings.schemaVersion < 1) {
      return const ValidationFailure('The stored settings schema is invalid.');
    }
    return null;
  }
}
