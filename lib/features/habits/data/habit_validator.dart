import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit_options.dart';

/// Validates persisted and user-supplied habit fields consistently.
Failure? validateHabitFields({
  required String id,
  required String name,
  required String description,
  required String iconKey,
  required String colorKey,
  required String categoryKey,
  required Iterable<int> weekdays,
}) {
  final trimmedName = name.trim();
  final trimmedDescription = description.trim();
  if (id.trim().isEmpty) {
    return const ValidationFailure('Habit id is missing.');
  }
  if (trimmedName.isEmpty) {
    return const ValidationFailure('Enter a habit name.');
  }
  if (trimmedName.length > 60) {
    return const ValidationFailure(
      'Keep the habit name to 60 characters or fewer.',
    );
  }
  if (trimmedDescription.length > 240) {
    return const ValidationFailure(
      'Keep the description to 240 characters or fewer.',
    );
  }
  if (!HabitIconKeys.all.contains(iconKey)) {
    return const ValidationFailure('Choose a valid habit icon.');
  }
  if (!HabitColorKeys.all.contains(colorKey)) {
    return const ValidationFailure('Choose a valid habit color.');
  }
  if (categoryKey.toHabitCategory() == null) {
    return const ValidationFailure('Choose a valid habit category.');
  }
  final days = weekdays.toList();
  if (days.isEmpty) {
    return const ValidationFailure('Select at least one weekday.');
  }
  if (days.any((day) => !HabitWeekdays.isValid(day))) {
    return const ValidationFailure('Select valid weekdays.');
  }
  if (days.toSet().length != days.length) {
    return const ValidationFailure('Select each weekday only once.');
  }
  return null;
}
