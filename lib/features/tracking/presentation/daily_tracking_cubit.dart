import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/local_date_keys.dart';
import 'package:habitchi/features/tracking/data/today_provider.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_loader.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_refresh_coordinator.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_transitions.dart';
import 'package:injectable/injectable.dart';

/// ViewModel for the daily completion list and actions.
@injectable
class DailyTrackingCubit extends Cubit<DailyTrackingState> {
  DailyTrackingCubit(HabitRepository habits, this._completions, this._today)
    : _loader = DailyTrackingLoader(habits, _completions),
      super(const DailyTrackingState()) {
    _refresh = DailyTrackingRefreshCoordinator(_today, _load);
  }

  final CompletionRepository _completions;
  final TodayProvider _today;
  final DailyTrackingLoader _loader;
  late final DailyTrackingRefreshCoordinator _refresh;

  Future<void> start() => _refresh.start();

  Future<void> resume() => _refresh.resume();

  Future<void> refresh() => _refresh.refresh();

  Future<void> complete(String habitId) => _mutate(habitId, true);

  Future<void> undo(String habitId) => _mutate(habitId, false);

  Future<void> _load(int generation, String dateKey, bool authoritative) async {
    emit(state.beginLoading());
    final result = await _loader.load(dateKey);
    if (isClosed || _refresh.isStale(generation)) return;
    result.fold(
      (failure) {
        if (!isClosed) emit(state.loadFailed(failure.message, authoritative));
      },
      (items) {
        if (!isClosed) emit(state.loadSucceeded(dateKey, items, authoritative));
      },
    );
  }

  Future<void> _mutate(String habitId, bool complete) async {
    if (isClosed || state.isPending(habitId)) return;
    if (!LocalDateKeys.isValid(state.dateKey)) return;
    final dateKey = state.dateKey;
    emit(state.actionStarted(habitId));
    try {
      final error = await _write(complete, habitId, dateKey);
      if (isClosed) return;
      if (error != null) {
        emit(state.actionFailed(habitId, error));
        return;
      }
      await _refresh.authoritative();
    } catch (error) {
      if (!isClosed) {
        emit(
          state.actionFailed(
            habitId,
            UnexpectedFailure(
              'Habit completion could not be updated.',
              cause: error,
            ).message,
          ),
        );
      }
      return;
    }
    if (!isClosed) emit(state.actionFinished(habitId));
  }

  Future<String?> _write(bool complete, String id, String dateKey) async {
    if (complete) {
      return (await _completions.complete(
        id,
        dateKey,
      )).fold<String?>((f) => f.message, (_) => null);
    }
    return (await _completions.undo(
      id,
      dateKey,
    )).fold<String?>((f) => f.message, (_) => null);
  }

  @override
  Future<void> close() {
    _refresh.close();
    return super.close();
  }
}
