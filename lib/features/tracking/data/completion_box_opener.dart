import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/completion_storage_guard.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';

/// Opens and caches the typed completion box once.
@lazySingleton
class CompletionBoxOpener {
  void useBoxForTesting(Box<HabitCompletion> box) => _box = box;

  Box<HabitCompletion>? _box;

  Future<Result<Box<HabitCompletion>>> open() async {
    try {
      final cached = _box;
      if (cached != null && cached.isOpen) {
        return Right<Failure, Box<HabitCompletion>>(cached);
      }
      final box = await Hive.openBox<HabitCompletion>(
        HiveBoxNames.habitCompletions,
      );
      _box = box;
      return Right<Failure, Box<HabitCompletion>>(box);
    } catch (error) {
      return Left<Failure, Box<HabitCompletion>>(
        CompletionStorageGuard.failure('openBox', error),
      );
    }
  }
}
