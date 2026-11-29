import 'package:material_ui/material_ui.dart';

/// Shown when a deep link points to a habit that is no longer stored.
class HabitMissingView extends StatelessWidget {
  const HabitMissingView({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.search_off, size: 48),
            const SizedBox(height: 12),
            const Text(
              'This habit no longer exists.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextButton(onPressed: onBack, child: const Text('Back to habits')),
          ],
        ),
      ),
    );
  }
}
