/// Pure local-calendar helpers for the next midnight boundary.
abstract final class LocalMidnight {
  /// The next local midnight after [now], using local date construction.
  static DateTime next(DateTime now) {
    return DateTime(now.year, now.month, now.day + 1);
  }

  /// Duration until the next local midnight.
  ///
  /// DateTime.difference handles 23-hour and 25-hour local days.
  static Duration durationFrom(DateTime now) => next(now).difference(now);
}
