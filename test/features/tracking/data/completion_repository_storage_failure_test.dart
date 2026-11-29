import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/core/errors/unexpected_failure.dart';
import 'package:habitchi/features/habits/data/habit_repository.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_key.dart';
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_writer.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';

import '../../../helpers/completion_storage_fakes.dart';
import '../../../helpers/completion_test_data.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';

CompletionRepositoryImpl _repository(
  CompletionBoxOpener opener,
  HabitRepository habits,
) {
  return CompletionRepositoryImpl(
    CompletionWriter(
      HabitCompletionBoxStore(opener),
      habits,
      FakeTodayProvider(DateTime.utc(2026, 1, 5)),
    ),
  );
}

void main() {
  test('failed write leaves no partial record and retry succeeds', () async {
    final box = SwitchableCompletionBox()..failWrite = true;
    final repository = _repository(
      CompletionBoxOpener()..useBoxForTesting(box),
      FakeHabitRepository([validHabit(id: 'habit-1')]),
    );

    final failure = completionFailureOf(
      await repository.complete('habit-1', completionTestDate),
    );
    expect(failure, isA<StorageFailure>());
    expect((failure! as StorageFailure).operation, 'write');
    expect(box.length, 0);

    box.failWrite = false;
    final created = completionValueOf(
      await repository.complete('habit-1', completionTestDate),
    );
    expect(box.length, 1);
    expect(box.containsKey(completionKey('habit-1', completionTestDate)), true);
    expect(created.dateKey, completionTestDate);
  });

  test('habit dependency exceptions become a result failure', () async {
    final box = SwitchableCompletionBox();
    final habits = FakeHabitRepository([validHabit(id: 'habit-1')])
      ..readError = StateError('habit store unavailable');
    final repository = _repository(
      CompletionBoxOpener()..useBoxForTesting(box),
      habits,
    );

    final failure = completionFailureOf(
      await repository.complete('habit-1', completionTestDate),
    );
    expect(failure, isA<UnexpectedFailure>());
    expect(box.length, 0);
  });
}
