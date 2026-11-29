import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/features/habits/data/habit_options.dart';
import 'package:habitchi/features/habits/data/habit_validator.dart';

Failure? validate({
  String id = 'habit-1',
  String name = 'Read',
  String description = 'Daily reading',
  String iconKey = HabitIconKeys.book,
  String colorKey = HabitColorKeys.purple,
  String categoryKey = 'learning',
  Iterable<int> weekdays = const <int>{1},
}) {
  return validateHabitFields(
    id: id,
    name: name,
    description: description,
    iconKey: iconKey,
    colorKey: colorKey,
    categoryKey: categoryKey,
    weekdays: weekdays,
  );
}

void main() {
  test('accepts a 60-character name and rejects 61', () {
    expect(validate(name: 'a' * 60), isNull);
    expect(validate(name: 'a' * 61)?.message, contains('60 characters'));
  });

  test('accepts a 240-character description and rejects 241', () {
    expect(validate(description: 'a' * 240), isNull);
    expect(
      validate(description: 'a' * 241)?.message,
      contains('240 characters'),
    );
  });

  test('accepts all seven weekdays', () {
    expect(validate(weekdays: HabitWeekdays.all), isNull);
  });

  test('rejects duplicate weekdays', () {
    expect(
      validate(weekdays: const <int>[1, 1, 2])?.message,
      contains('only once'),
    );
  });

  test('rejects invalid icon and color keys', () {
    expect(validate(iconKey: 'unknown')?.message, contains('icon'));
    expect(validate(colorKey: 'unknown')?.message, contains('color'));
  });

  test('rejects whitespace-only names', () {
    expect(validate(name: '   ')?.message, 'Enter a habit name.');
  });

  test('rejects missing ids', () {
    expect(validate(id: ' ')?.message, 'Habit id is missing.');
  });
}
