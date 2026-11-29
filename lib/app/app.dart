import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/app/router/app_router.dart';
import 'package:habitchi/app/router/route_title.dart';
import 'package:habitchi/app/theme/app_theme.dart';
import 'package:habitchi/app/theme/theme_mode_cubit.dart';
import 'package:habitchi/app/theme/theme_mode_x.dart';
import 'package:habitchi/features/home/presentation/home_page.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_cubit.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_page.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/splash/presentation/splash_cubit.dart';
import 'package:habitchi/features/splash/presentation/splash_page.dart';
import 'package:habitchi/shared/widgets/placeholder_page.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget: composes DI, theming and the single GoRouter instance.
class HabitchiApp extends StatelessWidget {
  const HabitchiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ThemeModeCubit>(),
      child: const HabitchiAppView(),
    );
  }
}

class HabitchiAppView extends StatefulWidget {
  const HabitchiAppView({super.key});

  @override
  State<HabitchiAppView> createState() => _HabitchiAppViewState();
}

class _HabitchiAppViewState extends State<HabitchiAppView> {
  late final GoRouter _router = _createRouter();

  @override
  void initState() {
    super.initState();
    unawaited(context.read<ThemeModeCubit>().initialize());
  }

  GoRouter _createRouter() {
    return AppRouter(
      settings: getIt<SettingsRepository>(),
      splashBuilder: (context, state) => BlocProvider(
        create: (_) => getIt<SplashCubit>(),
        child: const SplashPage(),
      ),
      onboardingBuilder: (context, state) => BlocProvider(
        create: (_) => getIt<OnboardingCubit>(),
        child: const OnboardingPage(),
      ),
      homeBuilder: (context, state) => const HomePage(),
      placeholderBuilder: (context, state) =>
          PlaceholderPage(title: routeTitle(state.matchedLocation)),
    ).create();
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.select(
      (ThemeModeCubit cubit) => cubit.state.mode.flutterMode,
    );
    return MaterialApp.router(
      title: 'Habitchi',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      routerConfig: _router,
    );
  }
}
