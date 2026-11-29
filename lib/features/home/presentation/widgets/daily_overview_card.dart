import 'package:habitchi/features/home/presentation/daily_date_label.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_state.dart';
import 'package:material_ui/material_ui.dart';

/// Local-date heading and completed-versus-scheduled progress.
class DailyOverviewCard extends StatelessWidget {
  const DailyOverviewCard({super.key, required this.state});

  final DailyTrackingState state;

  @override
  Widget build(BuildContext context) {
    final scheduled = state.scheduledCount;
    final completed = state.completedCount;
    final value = scheduled == 0 ? 0.0 : completed / scheduled;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              dailyDateLabel(state.dateKey),
              key: const Key('daily-date-label'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  '$completed of $scheduled complete',
                  key: const Key('daily-progress-text'),
                ),
                Text('${(value * 100).round()}%'),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: value,
              key: const Key('daily-progress-indicator'),
            ),
          ],
        ),
      ),
    );
  }
}
