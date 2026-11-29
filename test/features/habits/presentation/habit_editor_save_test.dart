import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_state.dart';

import '../../../helpers/fake_habit_repository.dart';

void _fill(HabitEditorCubit cubit) {
  cubit
    ..setName('Read')
    ..setDescription('Daily reading')
    ..setIcon('book')
    ..setColor('purple')
    ..setCategory('learning')
    ..toggleWeekday(1);
}

void main() {
  late FakeHabitRepository repository;

  setUp(() {
    repository = FakeHabitRepository(<Habit>[]);
  });

  test('save creates a valid habit and reaches saved state', () async {
    final cubit = HabitEditorCubit(repository)..startCreate();
    _fill(cubit);

    await cubit.save();

    expect(cubit.state.status, HabitEditorStatus.saved);
    expect(
      (await repository.readAll()).fold((_) => null, (habits) => habits),
      hasLength(1),
    );
  });

  test('save updates an existing habit without changing its id', () async {
    final existing = Habit(
      id: 'stable-id',
      name: 'Old',
      description: '',
      iconKey: 'bolt',
      colorKey: 'purple',
      categoryKey: 'health',
      weekdays: const <int>[1],
    );
    repository = FakeHabitRepository(<Habit>[existing]);
    final cubit = HabitEditorCubit(repository);
    await cubit.startEdit('stable-id');
    cubit.setName('New');

    await cubit.save();

    expect(cubit.state.status, HabitEditorStatus.saved);
    final stored = (await repository.read('stable-id'))
        .fold((_) => null, (habit) => habit);
    expect(stored?.id, 'stable-id');
    expect(stored?.name, 'New');
  });

  test('save exposes validation failures', () async {
    final cubit = HabitEditorCubit(repository)..startCreate();

    await cubit.save();

    expect(cubit.state.status, HabitEditorStatus.saveFailure);
    expect(cubit.state.errorMessage, 'Enter a habit name.');
  });

  test('save exposes expected storage failures', () async {
    repository.saveFailure = const ValidationFailure('Storage rejected.');
    final cubit = HabitEditorCubit(repository)..startCreate();
    _fill(cubit);

    await cubit.save();

    expect(cubit.state.status, HabitEditorStatus.saveFailure);
    expect(cubit.state.errorMessage, 'Storage rejected.');
  });

  test('save maps unexpected errors to a save failure', () async {
    repository.saveError = StateError('boom');
    final cubit = HabitEditorCubit(repository)..startCreate();
    _fill(cubit);

    await cubit.save();

    expect(cubit.state.status, HabitEditorStatus.saveFailure);
    expect(cubit.state.errorMessage, 'Habit could not be saved.');
  });
}
