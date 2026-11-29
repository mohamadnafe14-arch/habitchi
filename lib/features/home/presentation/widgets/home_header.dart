import 'package:habitchi/app/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Branded greeting shown at the top of the placeholder home screen.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[AppPalette.primary, AppPalette.primaryDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Welcome to Habitchi',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Build habits. Evolve yourself.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
