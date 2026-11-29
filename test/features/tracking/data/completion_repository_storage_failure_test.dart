import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/core/errors/storage_failure.dart';
import 'package:habitchi/features/tracking/data/completion_box_opener.dart';
import 'package:habitchi/features/tracking/data/completion_repository_impl.dart';
import 'package:habitchi/features/tracking/data/completion_writer.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';
import 'package:habitchi/features/tracking/data/habit_completion_box_store.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/completion_test_data.dart';
import '../../../helpers/fake_habit_repository.dart';
import '../../../helpers/fake_today_provider.dart';
import '../../../helpers/habit_test_data.dart';

class _ThrowingBox extends Mock implements Box<HabitCompletion> {
  @override
  bool get isOpen => true;

  @override
  Future<void> put(dynamic key, HabitCompletion value) async {
    throw StateError('storage unavailable');
  }
}

void main() {
  test('maps Hive write failures to StorageFailure', () async {
    final opener = CompletionBoxOpener()..useBoxForTesting(_ThrowingBox());
    final store = HabitCompletionBoxStore(opener);
    final repository = CompletionRepositoryImpl(
      CompletionWriter(
        store,
        FakeHabitRepository([validHabit(id: 'habit-1')]),
        FakeTodayProvider(DateTime.utc(2026, 1, 5)),
      ),
    );

    final failure = completionFailureOf(
      await repository.complete('habit-1', completionTestDate),
    );

    expect(failure, isA<StorageFailure>());
    expect((failure! as StorageFailure).operation, 'write');
  });
}
