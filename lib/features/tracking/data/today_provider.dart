import 'package:injectable/injectable.dart';

/// Supplies the current local date/time without depending on the system clock.
abstract interface class TodayProvider {
  DateTime now();
}

@LazySingleton(as: TodayProvider)
class SystemTodayProvider implements TodayProvider {
  @override
  DateTime now() => DateTime.now();
}
