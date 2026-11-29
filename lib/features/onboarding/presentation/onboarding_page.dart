import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_cubit.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_state.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_steps.dart';
import 'package:habitchi/features/onboarding/presentation/widgets/onboarding_indicator.dart';
import 'package:habitchi/features/onboarding/presentation/widgets/onboarding_step_view.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        if (state.completed) context.go(RouteNames.home);
      },
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();
        final isLast = state.pageIndex == onboardingSteps.length - 1;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: cubit.complete,
                    child: const Text('Skip'),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: cubit.setPage,
                    children: [
                      for (final step in onboardingSteps)
                        OnboardingStepView(step: step),
                    ],
                  ),
                ),
                OnboardingIndicator(
                  count: onboardingSteps.length,
                  active: state.pageIndex,
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: FilledButton(
                    onPressed: () {
                      if (isLast) {
                        cubit.complete();
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Text(isLast ? 'Get started' : 'Next'),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
