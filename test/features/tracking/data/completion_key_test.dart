import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/tracking/data/completion_key.dart';

void main() {
  test('builds a deterministic key for valid identifiers', () {
    expect(completionKey('habit-1', '2026-01-05'), 'habit-1::2026-01-05');
  });

  test('rejects date keys that would make collisions possible', () {
    expect(
      () => completionKey('habit-1', 'bad::2026-01-05'),
      throwsArgumentError,
    );
  });
}
