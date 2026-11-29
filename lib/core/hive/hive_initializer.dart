import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:injectable/injectable.dart';

/// Cross-cutting Hive CE lifecycle, with no dependency on feature models.
@lazySingleton
class HiveInitializer {
  Future<Result<void>> initFlutter() async {
    try {
      await Hive.initFlutter();
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(
        StorageFailure(
          'Local storage could not be initialized.',
          operation: 'initFlutter',
          cause: error,
        ),
      );
    }
  }

  Future<Result<void>> close() async {
    try {
      await Hive.close();
      return const Right<Failure, void>(null);
    } catch (error) {
      return Left<Failure, void>(
        StorageFailure(
          'Local storage could not be closed.',
          operation: 'close',
          cause: error,
        ),
      );
    }
  }
}
