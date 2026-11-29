import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_options.dart';
import 'package:habitchi/features/habits/data/habit_validator.dart';
import 'package:uuid/uuid.dart';

/// User-editable habit fields before a stable record is created.
class HabitInput {
  const HabitInput({
    this.name = '',
    this.description = '',
    this.iconKey = HabitIconKeys.bolt,
    this.colorKey = HabitColorKeys.purple,
    this.categoryKey = HabitCategoryKeys.health,
    this.weekdays = const <int>{},
  });

  final String name;
  final String description;
  final String iconKey;
  final String colorKey;
  final String categoryKey;
  final Set<int> weekdays;

  HabitInput copyWith({
    String? name,
    String? description,
    String? iconKey,
    String? colorKey,
    String? categoryKey,
    Set<int>? weekdays,
  }) {
    return HabitInput(
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
      categoryKey: categoryKey ?? this.categoryKey,
      weekdays: weekdays ?? this.weekdays,
    );
  }

  Result<Habit> toHabit({String? id}) {
    final resolvedId = id ?? const Uuid().v4();
    final name = this.name.trim();
    final description = this.description.trim();
    final failure = validateHabitFields(
      id: resolvedId,
      name: name,
      description: description,
      iconKey: iconKey,
      colorKey: colorKey,
      categoryKey: categoryKey,
      weekdays: weekdays,
    );
    if (failure != null) return Left<Failure, Habit>(failure);
    final days = [...weekdays]..sort();
    return Right<Failure, Habit>(
      Habit(
        id: resolvedId,
        name: name,
        description: description,
        iconKey: iconKey,
        colorKey: colorKey,
        categoryKey: categoryKey,
        weekdays: days,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HabitInput &&
        other.name == name &&
        other.description == description &&
        other.iconKey == iconKey &&
        other.colorKey == colorKey &&
        other.categoryKey == categoryKey &&
        other.weekdays.length == weekdays.length &&
        other.weekdays.every(weekdays.contains);
  }

  @override
  int get hashCode => Object.hash(
    name,
    description,
    iconKey,
    colorKey,
    categoryKey,
    Object.hashAll([...weekdays]..sort()),
  );
}
