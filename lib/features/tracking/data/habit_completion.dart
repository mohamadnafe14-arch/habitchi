import 'package:habitchi/core/constants/type_ids.dart';
import 'package:hive_ce/hive_ce.dart';

part 'habit_completion.g.dart';

/// Immutable record of one habit completed on one local calendar day.
@HiveType(typeId: TypeIds.habitCompletion)
class HabitCompletion {
  const HabitCompletion({
    required this.id,
    required this.habitId,
    required this.dateKey,
    required this.completedAtMillis,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String habitId;

  @HiveField(2)
  final String dateKey;

  /// UTC instant for audit/order only; the day is always [dateKey].
  @HiveField(3)
  final int completedAtMillis;

  @override
  bool operator ==(Object other) {
    return other is HabitCompletion &&
        other.id == id &&
        other.habitId == habitId &&
        other.dateKey == dateKey &&
        other.completedAtMillis == completedAtMillis;
  }

  @override
  int get hashCode => Object.hash(id, habitId, dateKey, completedAtMillis);
}
