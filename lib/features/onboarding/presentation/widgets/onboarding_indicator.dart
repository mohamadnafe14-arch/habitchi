import 'package:habitchi/app/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Small dot row showing the current onboarding step.
class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({
    super.key,
    required this.count,
    required this.active,
  });

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < count; index++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: index == active ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: index == active
                  ? AppPalette.primary
                  : AppPalette.primary.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}
