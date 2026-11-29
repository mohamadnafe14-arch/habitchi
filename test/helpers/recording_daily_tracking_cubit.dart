import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';

/// Cubit double that records lifecycle entry points for wiring tests.
class RecordingDailyTrackingCubit extends DailyTrackingCubit {
  RecordingDailyTrackingCubit(super.habits, super.completions, super.today);

  int startCalls = 0;
  int resumeCalls = 0;

  @override
  Future<void> start() async {
    startCalls++;
    await super.start();
  }

  @override
  Future<void> resume() async {
    resumeCalls++;
    await super.resume();
  }
}
