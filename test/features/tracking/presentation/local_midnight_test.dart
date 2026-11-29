import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/tracking/presentation/local_midnight.dart';

void main() {
  test('computes the next local midnight with local construction', () {
    final now = DateTime(2026, 1, 5, 23, 59);

    expect(LocalMidnight.next(now), DateTime(2026, 1, 6));
    expect(LocalMidnight.durationFrom(now), const Duration(minutes: 1));
  });

  test('crosses month and year boundaries', () {
    expect(LocalMidnight.next(DateTime(2026, 1, 31, 12)), DateTime(2026, 2, 1));
    expect(
      LocalMidnight.next(DateTime(2026, 12, 31, 12)),
      DateTime(2027, 1, 1),
    );
  });

  test('uses local DateTime difference across a DST boundary', () {
    final now = DateTime(2026, 3, 8, 23, 30);
    final expected = DateTime(2026, 3, 9).difference(now);

    expect(LocalMidnight.durationFrom(now), expected);
  });
}
