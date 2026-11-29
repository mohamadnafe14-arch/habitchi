import 'package:habitchi/shared/widgets/inline_error_retry.dart';
import 'package:material_ui/material_ui.dart';

/// Inline recovery UI for a failed onboarding completion write.
class OnboardingErrorBanner extends StatelessWidget {
  const OnboardingErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: InlineErrorRetry(message: message, onRetry: onRetry),
    );
  }
}
