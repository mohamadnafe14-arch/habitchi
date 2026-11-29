import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/constants/hive_box_names.dart';
import 'package:habitchi/core/constants/type_ids.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_repository.dart';
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_writer.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../helpers/completion_test_data.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';
import '../../../helpers/hive_test_helper.dart';

CompletionRepository _repository(CompletionBoxOpener opener) {
  return CompletionRepositoryImpl(
    CompletionWriter(
      HabitCompletionBoxStore(opener),
      FakeHabitRepository([validHabit(id: 'habit-1')]),
      FakeTodayProvider(DateTime.utc(2026, 1, 5)),
    ),
  );
}

Future<Box<HabitCompletion>> _openedBox(CompletionBoxOpener opener) async {
  return (await opener.open()).fold(
    (failure) => fail('Expected an open box but got $failure'),
    (box) => box,
  );
}

void main() {
  late Directory dir;

  setUp(() async => dir = await initTestHive());

  tearDown(() async => closeTestHive(dir));

  test('records survive restart through the production opener', () async {
    final opener = CompletionBoxOpener();
    final created = completionValueOf(
      await _repository(opener).complete('habit-1', completionTestDate),
    );

    await Hive.close();
    Hive.init(dir.path);
    expect(Hive.isAdapterRegistered(TypeIds.habitCompletion), isTrue);

    final reopened = CompletionBoxOpener();
    final restored = completionsValueOf(await _repository(reopened).readAll());
    final box = await _openedBox(reopened);
    expect(box.name, HiveBoxNames.habitCompletions);
    expect(box.isOpen, isTrue);
    expect(restored, <HabitCompletion>[created]);
  });

  test('a cached closed box is reopened by the production opener', () async {
    final opener = CompletionBoxOpener();
    final repository = _repository(opener);
    final created = completionValueOf(
      await repository.complete('habit-1', completionTestDate),
    );

    final cached = await _openedBox(opener);
    await cached.close();
    expect(cached.isOpen, isFalse);

    final restored = completionsValueOf(await repository.readAll());
    final reopened = await _openedBox(opener);
    expect(reopened.name, HiveBoxNames.habitCompletions);
    expect(restored, <HabitCompletion>[created]);
  });
}
