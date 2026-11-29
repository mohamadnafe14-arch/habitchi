import 'package:habitchi/features/tracking/data/local_date_keys.dart';

/// Deterministic, collision-safe Hive key for one validated habit/day record.
String completionKey(String habitId, String dateKey) {
  if (!LocalDateKeys.isValid(dateKey)) {
    throw ArgumentError.value(dateKey, 'dateKey', 'Invalid local date key.');
  }
  return '$habitId::$dateKey';
}
