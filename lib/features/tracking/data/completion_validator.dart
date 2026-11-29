import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/local_date_keys.dart';

/// Validates completion inputs and stored records consistently.
Failure? validateDateKey(String dateKey) {
  if (!LocalDateKeys.isValid(dateKey)) {
    return const ValidationFailure('Enter a valid calendar date.');
  }
  return null;
}

Failure? validateCompletionRequest({
  required String habitId,
  required String dateKey,
}) {
  if (habitId.trim().isEmpty) {
    return const ValidationFailure('Habit id is missing.');
  }
  return validateDateKey(dateKey);
}

/// Identifiers are stable non-empty strings: creation emits UUID v4, while
/// stored ids are only checked for presence, matching Habit validation policy.
Failure? validateHabitCompletion(HabitCompletion completion) {
  if (completion.id.trim().isEmpty) {
    return const ValidationFailure('Completion id is missing.');
  }
  return validateCompletionRequest(
    habitId: completion.habitId,
    dateKey: completion.dateKey,
  );
}
