import 'package:habitchi/features/habits/data/habit_input.dart';

/// Lifecycle of the create/edit form.
enum HabitEditorStatus {
  initial,
  loading,
  editing,
  saving,
  loadFailure,
  notFound,
  saveFailure,
  saved,
}

class HabitEditorState {
  const HabitEditorState({
    this.status = HabitEditorStatus.initial,
    this.existingId,
    this.input = const HabitInput(),
    this.errorMessage,
  });

  final HabitEditorStatus status;
  final String? existingId;
  final HabitInput input;
  final String? errorMessage;

  bool get isBusy =>
      status == HabitEditorStatus.loading || status == HabitEditorStatus.saving;

  bool get isFormEditable =>
      status == HabitEditorStatus.editing ||
      status == HabitEditorStatus.saveFailure;

  bool get isEditingExisting => existingId != null;

  HabitEditorState copyWith({
    HabitEditorStatus? status,
    String? existingId,
    bool clearExistingId = false,
    HabitInput? input,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HabitEditorState(
      status: status ?? this.status,
      existingId: clearExistingId ? null : existingId ?? this.existingId,
      input: input ?? this.input,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HabitEditorState &&
        other.status == status &&
        other.existingId == existingId &&
        other.input == input &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(status, existingId, input, errorMessage);
}
