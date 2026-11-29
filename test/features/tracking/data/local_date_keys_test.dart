import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/features/tracking/data/local_date_keys.dart';

void main() {
  group('LocalDateKeys', () {
    test('builds a canonical key from local date fields', () {
      expect(LocalDateKeys.from(DateTime(2026, 1, 2)), '2026-01-02');
      expect(LocalDateKeys.from(DateTime(2026, 11, 29)), '2026-11-29');
    });

    test('keeps the local calendar day around midnight', () {
      expect(LocalDateKeys.from(DateTime(2025, 12, 31, 23, 59)), '2025-12-31');
      expect(LocalDateKeys.from(DateTime(2026, 1, 1, 0, 1)), '2026-01-01');
    });

    test('does not derive the key from a UTC instant', () {
      expect(LocalDateKeys.from(DateTime(2026, 1, 1, 0, 1)), '2026-01-01');
      expect(LocalDateKeys.tryParse('2026-01-01T00:00:00Z'), isNull);
    });

    test('parses valid keys', () {
      final parsed = LocalDateKeys.tryParse('2026-02-28');
      expect(parsed, isNotNull);
      expect(parsed!.year, 2026);
      expect(parsed.month, 2);
      expect(parsed.day, 28);
      expect(LocalDateKeys.isValid('2024-02-29'), isTrue);
    });

    test('rejects malformed and impossible keys', () {
      const invalid = <String>[
        '',
        '2026-1-01',
        '2026-01-1',
        '2026-02-30',
        '2025-02-29',
        '0000-01-01',
        '10000-01-01',
        '2026-01-01T00:00:00Z',
      ];
      for (final key in invalid) {
        expect(LocalDateKeys.isValid(key), isFalse, reason: key);
        expect(LocalDateKeys.tryParse(key), isNull, reason: key);
      }
      expect(() => LocalDateKeys.parse('2026-02-30'), throwsFormatException);
    });

    test('rejects years the key format cannot represent', () {
      expect(
        () => LocalDateKeys.from(DateTime(10000, 1, 1)),
        throwsArgumentError,
      );
      expect(() => LocalDateKeys.from(DateTime(0, 1, 1)), throwsArgumentError);
    });

    test('maps weekdays from Monday 1 through Sunday 7', () {
      expect(LocalDateKeys.weekday('2026-01-05'), 1);
      expect(LocalDateKeys.weekday('2026-01-11'), 7);
      expect(LocalDateKeys.weekday('2026-03-08'), 7);
    });
  });
}
