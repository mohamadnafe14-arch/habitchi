import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_storage_guard.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';

/// Owns typed completion reads and writes; validation stays in the repository.
@lazySingleton
class HabitCompletionBoxStore {
  HabitCompletionBoxStore(this._opener);

  final CompletionBoxOpener _opener;

  @visibleForTesting
  void useBoxForTesting(Box<HabitCompletion> box) =>
      _opener.useBoxForTesting(box);

  Future<Result<List<HabitCompletion>>> readAll() async {
    final opened = await _opener.open();
    return opened.fold(
      (failure) => Left<Failure, List<HabitCompletion>>(failure),
      (box) {
        try {
          final completions = <HabitCompletion>[];
          for (final key in box.keys) {
            final completion = box.get(key);
            if (completion == null) continue;
            final mismatch = CompletionStorageGuard.keyMismatch(
              key,
              completion,
            );
            if (mismatch != null) {
              return Left<Failure, List<HabitCompletion>>(mismatch);
            }
            completions.add(completion);
          }
          return Right<Failure, List<HabitCompletion>>(completions);
        } catch (error) {
          return Left<Failure, List<HabitCompletion>>(
            CompletionStorageGuard.failure('readAll', error),
          );
        }
      },
    );
  }

  Future<Result<HabitCompletion?>> read(String key) async {
    final opened = await _opener.open();
    return opened.fold((failure) => Left<Failure, HabitCompletion?>(failure), (
      box,
    ) {
      try {
        final completion = box.get(key);
        if (completion == null) {
          return const Right<Failure, HabitCompletion?>(null);
        }
        final mismatch = CompletionStorageGuard.keyMismatch(key, completion);
        if (mismatch != null) return Left<Failure, HabitCompletion?>(mismatch);
        return Right<Failure, HabitCompletion?>(completion);
      } catch (error) {
        return Left<Failure, HabitCompletion?>(
          CompletionStorageGuard.failure('read', error),
        );
      }
    });
  }

  Future<Result<void>> put(String key, HabitCompletion completion) async {
    final opened = await _opener.open();
    final mismatch = CompletionStorageGuard.keyMismatch(key, completion);
    if (mismatch != null) return Left<Failure, void>(mismatch);
    return opened.fold((failure) => Left<Failure, void>(failure), (box) async {
      try {
        await box.put(key, completion);
        return const Right<Failure, void>(null);
      } catch (error) {
        return Left<Failure, void>(
          CompletionStorageGuard.failure('write', error),
        );
      }
    });
  }

  Future<Result<void>> delete(String key) async {
    final opened = await _opener.open();
    return opened.fold((failure) => Left<Failure, void>(failure), (box) async {
      try {
        await box.delete(key);
        return const Right<Failure, void>(null);
      } catch (error) {
        return Left<Failure, void>(
          CompletionStorageGuard.failure('delete', error),
        );
      }
    });
  }
}
