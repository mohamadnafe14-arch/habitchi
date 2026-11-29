/// Fixed, stable identifiers for M1 habit options.
enum HabitCategory {
  health,
  learning,
  fitness,
  mindfulness,
  productivity,
  other,
}

abstract final class HabitCategoryKeys {
  static const String health = 'health';
  static const String learning = 'learning';
  static const String fitness = 'fitness';
  static const String mindfulness = 'mindfulness';
  static const String productivity = 'productivity';
  static const String other = 'other';
}

extension HabitCategoryX on HabitCategory {
  String get key => switch (this) {
    HabitCategory.health => HabitCategoryKeys.health,
    HabitCategory.learning => HabitCategoryKeys.learning,
    HabitCategory.fitness => HabitCategoryKeys.fitness,
    HabitCategory.mindfulness => HabitCategoryKeys.mindfulness,
    HabitCategory.productivity => HabitCategoryKeys.productivity,
    HabitCategory.other => HabitCategoryKeys.other,
  };

  String get label => switch (this) {
    HabitCategory.health => 'Health',
    HabitCategory.learning => 'Learning',
    HabitCategory.fitness => 'Fitness',
    HabitCategory.mindfulness => 'Mindfulness',
    HabitCategory.productivity => 'Productivity',
    HabitCategory.other => 'Other',
  };
}

extension HabitCategoryKeyX on String {
  HabitCategory? toHabitCategory() {
    for (final category in HabitCategory.values) {
      if (category.key == this) return category;
    }
    return null;
  }
}

abstract final class HabitColorKeys {
  static const String purple = 'purple';
  static const String green = 'green';
  static const String blue = 'blue';
  static const String orange = 'orange';
  static const String pink = 'pink';

  static const Set<String> all = <String>{purple, green, blue, orange, pink};
}

abstract final class HabitIconKeys {
  static const String bolt = 'bolt';
  static const String book = 'book';
  static const String heart = 'heart';
  static const String leaf = 'leaf';
  static const String sparkle = 'sparkle';
  static const String water = 'water';

  static const Set<String> all = <String>{
    bolt,
    book,
    heart,
    leaf,
    sparkle,
    water,
  };
}

abstract final class HabitWeekdays {
  static const List<int> all = <int>[1, 2, 3, 4, 5, 6, 7];

  static bool isValid(int day) => day >= 1 && day <= 7;

  static String label(int day) => switch (day) {
    1 => 'Mon',
    2 => 'Tue',
    3 => 'Wed',
    4 => 'Thu',
    5 => 'Fri',
    6 => 'Sat',
    7 => 'Sun',
    _ => 'Unknown',
  };
}
