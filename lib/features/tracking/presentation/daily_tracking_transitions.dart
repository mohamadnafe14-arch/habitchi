import 'package:habitchi/features/tracking/presentation/daily_habit_item.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';

/// Named transitions used by [DailyTrackingCubit].
extension DailyTrackingTransitions on DailyTrackingState {
  DailyTrackingState beginLoading() {
    return copyWith(status: DailyTrackingStatus.loading, clearLoadError: true);
  }

  DailyTrackingState loadSucceeded(
    String key,
    List<DailyHabitItem> rows,
    bool authoritative,
  ) {
    return copyWith(
      status: DailyTrackingStatus.success,
      dateKey: key,
      items: rows,
      clearLoadError: true,
      clearActionError: authoritative,
    );
  }

  DailyTrackingState loadFailed(String message, bool authoritative) {
    return copyWith(
      status: DailyTrackingStatus.failure,
      loadError: message,
      clearActionError: authoritative,
    );
  }

  DailyTrackingState actionStarted(String id) {
    return copyWith(
      pendingHabitIds: <String>{...pendingHabitIds, id},
      clearActionError: true,
    );
  }

  DailyTrackingState actionFailed(String id, String message) {
    return copyWith(pendingHabitIds: _without(id), actionError: message);
  }

  DailyTrackingState actionFinished(String id) {
    return copyWith(pendingHabitIds: _without(id));
  }

  Set<String> _without(String id) => <String>{...pendingHabitIds}..remove(id);
}
