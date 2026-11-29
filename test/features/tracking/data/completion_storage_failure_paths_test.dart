import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_writer.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';

import '../../../helpers/completion_storage_fakes.dart';
import '../../../helpers/completion_test_data.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';

CompletionRepositoryImpl _repository(CompletionBoxOpener opener) {
  return CompletionRepositoryImpl(
    CompletionWriter(
      HabitCompletionBoxStore(opener),
      FakeHabitRepository([validHabit(id: 'habit-1')]),
      FakeTodayProvider(DateTime.utc(2026, 1, 5)),
    ),
  );
}

void main() {
  test('maps box open failures during complete', () async {
    final box = SwitchableCompletionBox()..failOpen = true;
    final repository = _repository(
      CompletionBoxOpener()..useBoxForTesting(box),
    );

    final failure = completionFailureOf(
      await repository.complete('habit-1', completionTestDate),
    );
    expect(failure, isA<StorageFailure>());
    expect((failure! as StorageFailure).operation, 'openBox');
  });

  test('maps box read failures during readForDate', () async {
    final box = SwitchableCompletionBox()..failRead = true;
    final repository = _repository(
      CompletionBoxOpener()..useBoxForTesting(box),
    );

    final failure = completionFailureOf(
      await repository.readForDate(completionTestDate),
    );
    expect(failure, isA<StorageFailure>());
    expect((failure! as StorageFailure).operation, 'readAll');
  });

  test('maps box delete failures during undo', () async {
    final box = SwitchableCompletionBox()..failDelete = true;
    final repository = _repository(
      CompletionBoxOpener()..useBoxForTesting(box),
    );

    final failure = completionFailureOf(
      await repository.undo('habit-1', completionTestDate),
    );
    expect(failure, isA<StorageFailure>());
    expect((failure! as StorageFailure).operation, 'delete');
  });
}
