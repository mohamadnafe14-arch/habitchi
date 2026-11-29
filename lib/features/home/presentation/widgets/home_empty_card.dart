import 'package:habitchi/app/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Points users toward the now-available habit management screens.
class HomeEmptyCard extends StatelessWidget {
  const HomeEmptyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: <Widget>[
            Icon(
              Icons.auto_awesome_outlined,
              size: 56,
              color: AppPalette.neonGreen,
            ),
            const SizedBox(height: 16),
            Text(
              'Your habit journey starts here',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Open the Habits tab to create and organize your habits.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
