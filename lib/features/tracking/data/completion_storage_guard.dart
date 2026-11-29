import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/tracking/data/completion_key.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/local_date_keys.dart';

/// Shared key-consistency and storage-failure mapping for completion storage.
abstract final class CompletionStorageGuard {
  static ValidationFailure? keyMismatch(
    Object? key,
    HabitCompletion completion,
  ) {
    if (key is! String ||
        !LocalDateKeys.isValid(completion.dateKey) ||
        key != completionKey(completion.habitId, completion.dateKey)) {
      return const ValidationFailure(
        'Completion does not match its storage key.',
      );
    }
    return null;
  }

  static StorageFailure failure(String operation, Object error) {
    return StorageFailure(
      'Completion storage operation failed.',
      operation: operation,
      cause: error,
    );
  }
}
