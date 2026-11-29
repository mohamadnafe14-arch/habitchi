import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/completion_coordinator.dart';

Failure? _failureOf(Result<Object?> result) =>
    result.fold((failure) => failure, (_) => null);

Object? _valueOf(Result<Object?> result) => result.fold(
  (failure) => fail('Expected success but got $failure'),
  (v) => v,
);

void main() {
  test('serializes same-key operations and clears the queue', () async {
    final coordinator = CompletionCoordinator();
    final gate = Completer<void>();
    final first = coordinator.run<int>('key', () async {
      await gate.future;
      return const Right<Failure, int>(1);
    });
    final second = coordinator.run<int>(
      'key',
      () async => const Right<Failure, int>(2),
    );
    expect(coordinator.hasPendingOperations, isTrue);

    gate.complete();
    final results = await Future.wait([first, second]);
    expect(results.map(_valueOf), [1, 2]);
    expect(coordinator.hasPendingOperations, isFalse);
  });

  test('clears the queue after an async callback failure', () async {
    final coordinator = CompletionCoordinator();
    final result = await coordinator.run<int>('key', () async {
      throw StateError('async failure');
    });
    expect(_failureOf(result), isA<UnexpectedFailure>());
    expect(coordinator.hasPendingOperations, isFalse);
  });

  test('maps a synchronous callback throw into a result', () async {
    final coordinator = CompletionCoordinator();
    final result = await coordinator.run<int>('key', () {
      throw StateError('sync failure');
    });
    expect(_failureOf(result), isA<UnexpectedFailure>());
    expect(_failureOf(result)!.cause, isA<StateError>());
    expect(coordinator.hasPendingOperations, isFalse);
  });

  test('a later retry succeeds after a failed operation', () async {
    final coordinator = CompletionCoordinator();
    final failed = await coordinator.run<int>('key', () async {
      throw StateError('temporary failure');
    });
    final retry = await coordinator.run<int>(
      'key',
      () async => const Right<Failure, int>(7),
    );
    expect(_failureOf(failed), isA<UnexpectedFailure>());
    expect(_valueOf(retry), 7);
    expect(coordinator.hasPendingOperations, isFalse);
  });
}
