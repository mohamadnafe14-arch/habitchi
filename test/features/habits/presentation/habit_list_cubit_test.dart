import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/validation_failure.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_state.dart';

import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/habit_test_data.dart';

void main() {
  late FakeHabitRepository repository;

  setUp(() {
    repository = FakeHabitRepository(<Habit>[validHabit()]);
  });

  blocTest<HabitListCubit, HabitListState>(
    'load emits loading then success with stored habits',
    build: () => HabitListCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => [
      const HabitListState(status: HabitListStatus.loading),
      HabitListState(
        status: HabitListStatus.success,
        habits: <Habit>[validHabit()],
      ),
    ],
  );

  test('load reuses a successful result until forced', () async {
    final cubit = HabitListCubit(repository);
    await cubit.load();
    await cubit.load();
    expect(repository.readAllCalls, 1);

    await cubit.load(force: true);
    expect(repository.readAllCalls, 2);
  });

  blocTest<HabitListCubit, HabitListState>(
    'load exposes expected failures',
    build: () {
      repository.readAllFailure = const ValidationFailure('Unreadable habits.');
      return HabitListCubit(repository);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const HabitListState(status: HabitListStatus.loading),
      const HabitListState(
        status: HabitListStatus.failure,
        errorMessage: 'Unreadable habits.',
      ),
    ],
  );

  test('load maps unexpected errors to a failure state', () async {
    repository.readAllError = StateError('boom');
    final cubit = HabitListCubit(repository);

    await cubit.load();

    expect(cubit.state.status, HabitListStatus.failure);
    expect(cubit.state.errorMessage, 'Habits could not be loaded.');
  });

  test('delete removes a habit and reports success', () async {
    final cubit = HabitListCubit(repository);
    await cubit.load();

    final deleted = await cubit.delete('habit-1');

    expect(deleted, isTrue);
    expect(cubit.state.habits, isEmpty);
    expect(cubit.find('habit-1'), isNull);
  });

  test('delete reports failure without changing the list', () async {
    repository.deleteFailure = const ValidationFailure('Cannot delete.');
    final cubit = HabitListCubit(repository);
    await cubit.load();

    final deleted = await cubit.delete('habit-1');

    expect(deleted, isFalse);
    expect(cubit.state.status, HabitListStatus.failure);
    expect(cubit.state.habits, hasLength(1));
  });
}
