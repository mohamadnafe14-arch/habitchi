/// Deterministic Hive key for one habit/day completion.
String completionKey(String habitId, String dateKey) => '$habitId::$dateKey';
