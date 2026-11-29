import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';

const String completionTestDate = '2026-01-05';

HabitCompletion completionValueOf(Result<HabitCompletion> result) {
  return result.fold(
    (failure) => fail('Expected completion but got $failure'),
    (completion) => completion,
  );
}

List<HabitCompletion> completionsValueOf(Result<List<HabitCompletion>> result) {
  return result.fold(
    (failure) => fail('Expected completions but got $failure'),
    (completions) => completions,
  );
}

Failure? completionFailureOf(Result<dynamic> result) {
  return result.fold((failure) => failure, (_) => null);
}
