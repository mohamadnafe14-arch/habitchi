import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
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
  test('field updates are ignored while saving', () async {
    final gate = Completer<void>();
    final repository = FakeHabitRepository()..saveGate = gate.future;
    final cubit = HabitEditorCubit(repository)..startCreate();
    _fill(cubit);

    final saving = cubit.save();
    cubit.setName('Changed during save');
    expect(cubit.state.input.name, 'Read');

    gate.complete();
    await saving;
    expect(cubit.state.input.name, 'Read');
  });

  test('field updates are ignored after a successful save', () async {
    final repository = FakeHabitRepository();
    final cubit = HabitEditorCubit(repository)..startCreate();
    _fill(cubit);
    await cubit.save();

    cubit.setName('Changed after save');

    expect(cubit.state.status, HabitEditorStatus.saved);
    expect(cubit.state.input.name, 'Read');
  });

  test('duplicate save calls create only one habit', () async {
    final gate = Completer<void>();
    final repository = FakeHabitRepository()..saveGate = gate.future;
    final cubit = HabitEditorCubit(repository)..startCreate();
    _fill(cubit);

    final first = cubit.save();
    await cubit.save();
    gate.complete();
    await first;
    await cubit.save();

    expect(repository.createCalls, 1);
    expect(repository.updateCalls, 0);
  });
}
