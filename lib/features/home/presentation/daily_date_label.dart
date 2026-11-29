import 'package:habitchi/features/tracking/data/local_date_keys.dart';

const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Formats a local date key without converting it through UTC.
String dailyDateLabel(String dateKey) {
  final date = LocalDateKeys.tryParse(dateKey);
  if (date == null) return 'Today';
  return '${_weekdays[date.weekday - 1]}, '
      '${_months[date.month - 1]} ${date.day}, ${date.year}';
}
