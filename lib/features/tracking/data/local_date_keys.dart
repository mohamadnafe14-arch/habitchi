/// Strict local calendar date keys, independent of UTC conversion.
abstract final class LocalDateKeys {
  static const int minYear = 1;
  static const int maxYear = 9999;

  static final RegExp _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static String from(DateTime date) {
    if (date.year < minYear || date.year > maxYear) {
      throw ArgumentError.value(date.year, 'date.year', 'Unsupported year.');
    }
    return '${_pad(date.year, 4)}-${_pad(date.month, 2)}-${_pad(date.day, 2)}';
  }

  static DateTime? tryParse(String key) {
    final match = _pattern.firstMatch(key);
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (year < 1 || month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  static bool isValid(String key) => tryParse(key) != null;

  static DateTime parse(String key) {
    final date = tryParse(key);
    if (date == null) throw FormatException('Invalid date key.', key);
    return date;
  }

  static int weekday(String key) => parse(key).weekday;

  static String _pad(int value, int width) =>
      value.toString().padLeft(width, '0');
}
