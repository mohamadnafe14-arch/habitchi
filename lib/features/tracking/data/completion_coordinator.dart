import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/core/result/result.dart';

/// Serializes completion mutations per habit/day key in invocation order.
class CompletionCoordinator {
  final Map<String, Future<void>> _queues = {};

  @visibleForTesting
  bool get hasPendingOperations => _queues.isNotEmpty;

  Future<Result<T>> run<T>(String key, Future<Result<T>> Function() operation) {
    final previous = _queues[key] ?? Future.value();
    final current = previous.then((_) => Future.sync(operation)).catchError((
      Object error,
      StackTrace _,
    ) {
      return Left<Failure, T>(
        UnexpectedFailure('Completion operation could not run.', cause: error),
      );
    });
    final tail = current.then((_) {}, onError: (_) {});
    _queues[key] = tail;
    tail.whenComplete(() {
      if (identical(_queues[key], tail)) _queues.remove(key);
    });
    return current;
  }
}
