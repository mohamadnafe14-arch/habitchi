import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/features/habits/data/habit_input.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_state.dart';
import 'package:injectable/injectable.dart';

/// ViewModel for creating and editing one habit.
@injectable
class HabitEditorCubit extends Cubit<HabitEditorState> {
  HabitEditorCubit(this._repository) : super(const HabitEditorState());

  final HabitRepository _repository;

  void startCreate() => emit(
    state.copyWith(
      status: HabitEditorStatus.editing,
      clearExistingId: true,
      input: const HabitInput(),
      clearError: true,
    ),
  );

  Future<void> startEdit(String id) async {
    emit(state.copyWith(status: HabitEditorStatus.loading, clearError: true));
    try {
      final result = await _repository.read(id);
      result.fold(
        (failure) => _fail(HabitEditorStatus.loadFailure, failure),
        (habit) => emit(
          state.copyWith(
            status: HabitEditorStatus.editing,
            existingId: habit.id,
            input: HabitInput(
              name: habit.name,
              description: habit.description,
              iconKey: habit.iconKey,
              colorKey: habit.colorKey,
              categoryKey: habit.categoryKey,
              weekdays: habit.weekdays.toSet(),
            ),
            clearError: true,
          ),
        ),
      );
    } catch (error) {
      _fail(
        HabitEditorStatus.loadFailure,
        UnexpectedFailure('Habit could not be loaded.', cause: error),
      );
    }
  }

  void setName(String value) => _update(state.input.copyWith(name: value));

  void setDescription(String value) =>
      _update(state.input.copyWith(description: value));

  void setIcon(String value) => _update(state.input.copyWith(iconKey: value));

  void setColor(String value) => _update(state.input.copyWith(colorKey: value));

  void setCategory(String value) =>
      _update(state.input.copyWith(categoryKey: value));

  void toggleWeekday(int day) {
    final days = {...state.input.weekdays};
    if (!days.remove(day)) days.add(day);
    _update(state.input.copyWith(weekdays: days));
  }

  Future<void> save() async {
    if (state.isBusy || state.status == HabitEditorStatus.saved) return;
    emit(state.copyWith(status: HabitEditorStatus.saving, clearError: true));
    try {
      final result = state.isEditingExisting
          ? await _repository.update(state.existingId!, state.input)
          : await _repository.create(state.input);
      result.fold(
        (failure) => _fail(HabitEditorStatus.saveFailure, failure),
        (_) => emit(state.copyWith(status: HabitEditorStatus.saved)),
      );
    } catch (error) {
      _fail(
        HabitEditorStatus.saveFailure,
        UnexpectedFailure('Habit could not be saved.', cause: error),
      );
    }
  }

  void _update(HabitInput input) => emit(
    state.copyWith(
      status: HabitEditorStatus.editing,
      input: input,
      clearError: true,
    ),
  );

  void _fail(HabitEditorStatus status, Failure failure) =>
      emit(state.copyWith(status: status, errorMessage: failure.message));
}
