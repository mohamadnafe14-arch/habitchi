import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/failure.dart';
import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/habits/data/habit.dart';
import 'package:habitchi/features/habits/data/habit_input.dart';

HabitInput validHabitInput({String name = 'Read', Set<int>? weekdays}) {
  return HabitInput(
    name: name,
    description: 'Daily reading',
    iconKey: 'book',
    colorKey: 'purple',
    categoryKey: 'learning',
    weekdays: weekdays ?? const <int>{1, 3, 5},
  );
}

Habit validHabit({
  String id = 'habit-1',
  String name = 'Read',
  String categoryKey = 'learning',
  List<int>? weekdays,
}) {
  return Habit(
    id: id,
    name: name,
    description: 'Daily reading',
    iconKey: 'book',
    colorKey: 'purple',
    categoryKey: categoryKey,
    weekdays: weekdays ?? const <int>[1, 3, 5],
  );
}

Failure? habitFailureOf(Result<dynamic> result) =>
    result.fold((failure) => failure, (_) => null);

T habitValueOf<T>(Result<T> result) =>
    result.fold((failure) => fail(failure.message), (value) => value);
