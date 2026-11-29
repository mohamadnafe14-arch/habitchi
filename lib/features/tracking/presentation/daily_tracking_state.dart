import 'package:habitchi/features/tracking/presentation/daily_habit_item.dart';

/// Load status for the currently displayed local day.
enum DailyTrackingStatus { initial, loading, success, failure }

/// Immutable state for the daily tracking screen.
class DailyTrackingState {
  const DailyTrackingState({
    this.status = DailyTrackingStatus.initial,
    this.dateKey = '',
    this.items = const <DailyHabitItem>[],
    this.pendingHabitIds = const <String>{},
    this.loadError,
    this.actionError,
  });

  final DailyTrackingStatus status;
  final String dateKey;
  final List<DailyHabitItem> items;
  final Set<String> pendingHabitIds;
  final String? loadError;
  final String? actionError;

  int get scheduledCount => items.length;
  int get completedCount => items.where((item) => item.isCompleted).length;

  bool isPending(String habitId) => pendingHabitIds.contains(habitId);

  DailyTrackingState copyWith({
    DailyTrackingStatus? status,
    String? dateKey,
    List<DailyHabitItem>? items,
    Set<String>? pendingHabitIds,
    String? loadError,
    String? actionError,
    bool clearLoadError = false,
    bool clearActionError = false,
  }) {
    return DailyTrackingState(
      status: status ?? this.status,
      dateKey: dateKey ?? this.dateKey,
      items: items ?? this.items,
      pendingHabitIds: pendingHabitIds ?? this.pendingHabitIds,
      loadError: clearLoadError ? null : loadError ?? this.loadError,
      actionError: clearActionError ? null : actionError ?? this.actionError,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DailyTrackingState &&
        other.status == status &&
        other.dateKey == dateKey &&
        other.loadError == loadError &&
        other.actionError == actionError &&
        _sameItems(other.items, items) &&
        _samePending(other.pendingHabitIds, pendingHabitIds);
  }

  @override
  int get hashCode {
    return Object.hash(
      status,
      dateKey,
      loadError,
      actionError,
      Object.hashAll(items),
      Object.hashAllUnordered(pendingHabitIds),
    );
  }

  bool _sameItems(List<DailyHabitItem> left, List<DailyHabitItem> right) {
    if (left.length != right.length) return false;
    for (var i = 0; i < left.length; i++) {
      if (left[i] != right[i]) return false;
    }
    return true;
  }

  bool _samePending(Set<String> left, Set<String> right) {
    return left.length == right.length && left.every(right.contains);
  }
}
