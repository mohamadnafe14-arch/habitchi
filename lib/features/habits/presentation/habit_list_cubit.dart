import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/habits/presentation/habit_list_state.dart';
import 'package:injectable/injectable.dart';

/// ViewModel for the habit list and deletion flows.
@injectable
class HabitListCubit extends Cubit<HabitListState> {
  HabitListCubit(this._repository) : super(const HabitListState());

  final HabitRepository _repository;

  /// Invalidates results from loads superseded by a newer forced refresh.
  int _loadGeneration = 0;

  Future<void> load({bool force = false}) async {
    if (state.status != HabitListStatus.initial && !force) return;
    final generation = ++_loadGeneration;
    emit(state.copyWith(status: HabitListStatus.loading, clearError: true));
    try {
      final result = await _repository.readAll();
      if (generation != _loadGeneration) return;
      result.fold(
        (failure) => _fail(failure),
        (habits) => emit(
          state.copyWith(status: HabitListStatus.success, habits: habits),
        ),
      );
    } catch (error) {
      if (generation != _loadGeneration) return;
      _fail(UnexpectedFailure('Habits could not be loaded.', cause: error));
    }
  }

  Future<bool> delete(String id) async {
    if (state.isBusy) return false;
    emit(state.copyWith(status: HabitListStatus.loading, clearError: true));
    try {
      final result = await _repository.delete(id);
      return result.fold<bool>(
        (failure) {
          _fail(failure);
          return false;
        },
        (_) {
          final remaining = state.habits.where((habit) => habit.id != id);
          emit(
            state.copyWith(
              status: HabitListStatus.success,
              habits: [...remaining],
            ),
          );
          return true;
        },
      );
    } catch (error) {
      _fail(UnexpectedFailure('Habit could not be deleted.', cause: error));
      return false;
    }
  }

  Habit? find(String id) {
    for (final habit in state.habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  void _fail(Failure failure) {
    emit(
      state.copyWith(
        status: HabitListStatus.failure,
        errorMessage: failure.message,
      ),
    );
  }
}
