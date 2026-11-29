import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/habits/data/habit_input.dart';
import 'package:habitchi/features/habits/data/habit_options.dart';

import '../../../helpers/habit_test_data.dart';

void main() {
  test('treats weekday order as irrelevant to equality and hash', () {
    final original = validHabit(weekdays: null);
    final reordered = original.copyWith(weekdays: const <int>[5, 1, 3]);

    expect(original, reordered);
    expect(original.hashCode, reordered.hashCode);
  });

  test('copyWith preserves the stable id by default', () {
    final original = validHabit(id: 'stable-id');

    final renamed = original.copyWith(name: 'Renamed');

    expect(renamed.id, 'stable-id');
    expect(renamed.name, 'Renamed');
  });

  test('default input uses the fixed health category key', () {
    expect(const HabitInput().categoryKey, HabitCategoryKeys.health);
  });
}
