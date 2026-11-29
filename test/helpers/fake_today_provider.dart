import 'package:habitchi/features/tracking/data/today_provider.dart';

/// Deterministic clock for date and completion tests.
class FakeTodayProvider implements TodayProvider {
  FakeTodayProvider(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void setNow(DateTime value) => _now = value;
}
