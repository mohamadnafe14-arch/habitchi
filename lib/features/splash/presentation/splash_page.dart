import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/app/theme/app_palette.dart';
import 'package:habitchi/features/splash/presentation/splash_cubit.dart';
import 'package:habitchi/features/splash/presentation/splash_state.dart';
import 'package:habitchi/shared/widgets/error_retry_view.dart';
import 'package:material_ui/material_ui.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state.status != SplashStatus.ready) return;
        final target = state.onboardingComplete
            ? RouteNames.home
            : RouteNames.onboarding;
        context.go(target);
      },
      child: BlocBuilder<SplashCubit, SplashState>(
        builder: (context, state) {
          if (state.status == SplashStatus.failure) {
            return ErrorRetryView(
              title: 'Unable to start Habitchi',
              message: state.errorMessage ?? 'Startup failed.',
              onRetry: context.read<SplashCubit>().initialize,
            );
          }
          return const SplashView();
        },
      ),
    );
  }
}

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    unawaited(context.read<SplashCubit>().initialize());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[AppPalette.primary, AppPalette.primaryDark],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _opacity,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.bolt, size: 72, color: AppPalette.neonGreen),
                SizedBox(height: 24),
                Text(
                  'HABITCHI',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Build habits. Evolve yourself.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
