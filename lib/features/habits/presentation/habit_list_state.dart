import 'package:habitchi/features/habits/data/habit.dart';

/// Status of the habit list and delete operations.
enum HabitListStatus { initial, loading, success, failure }

class HabitListState {
  const HabitListState({
    this.status = HabitListStatus.initial,
    this.habits = const <Habit>[],
    this.errorMessage,
  });

  final HabitListStatus status;
  final List<Habit> habits;
  final String? errorMessage;

  bool get isBusy => status == HabitListStatus.loading;

  HabitListState copyWith({
    HabitListStatus? status,
    List<Habit>? habits,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HabitListState(
      status: status ?? this.status,
      habits: habits ?? this.habits,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HabitListState &&
        other.status == status &&
        other.errorMessage == errorMessage &&
        _sameHabits(other.habits, habits);
  }

  @override
  int get hashCode => Object.hash(status, errorMessage, Object.hashAll(habits));

  bool _sameHabits(List<Habit> left, List<Habit> right) {
    if (left.length != right.length) return false;
    for (var i = 0; i < left.length; i++) {
      if (left[i] != right[i]) return false;
    }
    return true;
  }
}
