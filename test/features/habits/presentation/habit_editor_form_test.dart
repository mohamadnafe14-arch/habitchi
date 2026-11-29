import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_input.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_state.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_test_data.dart';

void main() {
  late FakeHabitRepository repository;

  setUp(() {
    repository = FakeHabitRepository(<Habit>[validHabit()]);
  });

  blocTest<HabitEditorCubit, HabitEditorState>(
    'startCreate resets the form',
    build: () => HabitEditorCubit(repository),
    act: (cubit) => cubit.startCreate(),
    expect: () => [const HabitEditorState(status: HabitEditorStatus.editing)],
  );

  blocTest<HabitEditorCubit, HabitEditorState>(
    'field updates and weekday toggles keep the form editable',
    build: () => HabitEditorCubit(repository)..startCreate(),
    act: (cubit) async {
      cubit.setName('Read');
      cubit.toggleWeekday(1);
      cubit.toggleWeekday(3);
    },
    expect: () => [
      HabitEditorState(
        status: HabitEditorStatus.editing,
        input: const HabitInput(name: 'Read'),
      ),
      HabitEditorState(
        status: HabitEditorStatus.editing,
        input: const HabitInput(name: 'Read', weekdays: <int>{1}),
      ),
      HabitEditorState(
        status: HabitEditorStatus.editing,
        input: const HabitInput(name: 'Read', weekdays: <int>{1, 3}),
      ),
    ],
  );

  test('startEdit loads stored fields into the form', () async {
    final cubit = HabitEditorCubit(repository);

    await cubit.startEdit('habit-1');

    expect(cubit.state.status, HabitEditorStatus.editing);
    expect(cubit.state.existingId, 'habit-1');
    expect(cubit.state.input, validHabitInput());
  });

  test('startEdit exposes expected load failures', () async {
    repository.readFailure = const ValidationFailure('Missing habit.');
    final cubit = HabitEditorCubit(repository);

    await cubit.startEdit('habit-1');

    expect(cubit.state.status, HabitEditorStatus.loadFailure);
    expect(cubit.state.errorMessage, 'Missing habit.');
  });
}
