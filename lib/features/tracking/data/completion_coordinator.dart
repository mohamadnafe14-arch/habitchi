import 'package:habitchi/core/result/result.dart';
import 'package:habitchi/features/tracking/data/habit_completion.dart';

/// Coalesces concurrent completion operations for the same habit/day key.
class CompletionCoordinator {
  final Map<String, Future<Result<HabitCompletion>>> _inFlight = {};

  Future<Result<HabitCompletion>> run(
    String key,
    Future<Result<HabitCompletion>> Function() operation,
  ) {
    final pending = _inFlight[key];
    if (pending != null) return pending;
    final tracked = operation().whenComplete(() {
      _inFlight.remove(key);
    });
    _inFlight[key] = tracked;
    return tracked;
  }
}
