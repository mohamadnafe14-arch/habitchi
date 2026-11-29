import 'package:habitchi/features/home/presentation/widgets/daily_empty_state.dart';
import 'package:habitchi/features/home/presentation/widgets/daily_habit_tile.dart';
import 'package:habitchi/features/home/presentation/widgets/daily_overview_card.dart';
import 'package:habitchi/features/tracking/data/local_date_keys.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';
import 'package:habitchi/shared/widgets/inline_error_retry.dart';
import 'package:material_ui/material_ui.dart';

/// Renders DailyTrackingCubit state without owning any completion state.
class DailyHomeView extends StatelessWidget {
  const DailyHomeView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onComplete,
    required this.onUndo,
  });

  final DailyTrackingState state;
  final Future<void> Function() onRetry;
  final Future<void> Function(String habitId) onComplete;
  final Future<void> Function(String habitId) onUndo;

  @override
  Widget build(BuildContext context) {
    if (!LocalDateKeys.isValid(state.dateKey)) {
      return state.status == DailyTrackingStatus.failure
          ? _loadFailure(context)
          : const Center(
              key: Key('daily-home-loading'),
              child: Padding(
                padding: EdgeInsets.all(48),
                child: Text('Loading today’s habits…'),
              ),
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DailyOverviewCard(state: state),
        if (state.status == DailyTrackingStatus.loading)
          const LinearProgressIndicator(key: Key('daily-refresh-indicator')),
        if (state.loadError != null)
          KeyedSubtree(
            key: const Key('daily-load-error'),
            child: InlineErrorRetry(
              message: state.loadError!,
              onRetry: onRetry,
            ),
          ),
        if (state.actionError != null) _actionError(context),
        if (state.items.isEmpty)
          const DailyEmptyState()
        else
          for (final item in state.items)
            DailyHabitTile(
              item: item,
              pending: state.isPending(item.habit.id),
              onComplete: () => onComplete(item.habit.id),
              onUndo: () => onUndo(item.habit.id),
            ),
      ],
    );
  }

  Widget _loadFailure(BuildContext context) {
    return KeyedSubtree(
      key: const Key('daily-load-error'),
      child: InlineErrorRetry(
        message: state.loadError ?? 'Today’s habits could not be loaded.',
        onRetry: onRetry,
      ),
    );
  }

  Widget _actionError(BuildContext context) {
    return Card(
      key: const Key('daily-action-error'),
      child: ListTile(
        leading: Icon(
          Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Could not update this habit'),
        subtitle: Text(state.actionError!),
      ),
    );
  }
}
