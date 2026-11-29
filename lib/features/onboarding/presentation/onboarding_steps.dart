import 'package:material_ui/material_ui.dart';

class OnboardingStep {
  const OnboardingStep({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;
}

/// Provisional copy; refine with the approved brand voice later.
const List<OnboardingStep> onboardingSteps = <OnboardingStep>[
  OnboardingStep(
    title: 'Build habits',
    message: 'Small daily actions compound into a better you.',
    icon: Icons.grid_view_rounded,
  ),
  OnboardingStep(
    title: 'Track your streak',
    message: 'See your consistency grow day after day.',
    icon: Icons.local_fire_department_outlined,
  ),
  OnboardingStep(
    title: 'Evolve yourself',
    message: 'Earn XP and watch your mascot grow with you.',
    icon: Icons.auto_awesome,
  ),
];
