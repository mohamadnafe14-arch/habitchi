import 'package:material_ui/material_ui.dart';

/// Shown when the current local weekday has no scheduled habits.
class DailyEmptyState extends StatelessWidget {
  const DailyEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      key: Key('daily-empty-state'),
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          children: <Widget>[
            Icon(Icons.event_available_outlined, size: 48),
            SizedBox(height: 12),
            Text('No habits scheduled for today', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
