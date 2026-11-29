import 'package:habitchi/core/constants/type_ids.dart';
import 'package:hive_ce/hive_ce.dart';

part 'habit.g.dart';

/// Persisted habit record. Identifiers are stable UUID strings.
@HiveType(typeId: TypeIds.habit)
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
    required this.colorKey,
    required this.categoryKey,
    required this.weekdays,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String iconKey;

  @HiveField(4)
  final String colorKey;

  @HiveField(5)
  final String categoryKey;

  @HiveField(6)
  final List<int> weekdays;

  Habit copyWith({
    String? id,
    String? name,
    String? description,
    String? iconKey,
    String? colorKey,
    String? categoryKey,
    List<int>? weekdays,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
      categoryKey: categoryKey ?? this.categoryKey,
      weekdays: weekdays ?? this.weekdays,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is Habit &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.iconKey == iconKey &&
        other.colorKey == colorKey &&
        other.categoryKey == categoryKey &&
        _sameWeekdays(other.weekdays, weekdays);
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    iconKey,
    colorKey,
    categoryKey,
    Object.hashAll([...weekdays]..sort()),
  );

  bool _sameWeekdays(List<int> left, List<int> right) {
    if (left.length != right.length) return false;
    final sortedLeft = [...left]..sort();
    final sortedRight = [...right]..sort();
    for (var i = 0; i < sortedLeft.length; i++) {
      if (sortedLeft[i] != sortedRight[i]) return false;
    }
    return true;
  }
}
