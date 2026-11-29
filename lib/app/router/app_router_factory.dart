import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitchi/app/di/injector.dart';
import 'package:habitchi/app/router/app_route_observer.dart';
import 'package:habitchi/app/router/app_router.dart';
import 'package:habitchi/app/router/route_title.dart';
import 'package:habitchi/features/habits/presentation/habit_details_page.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_page.dart';
import 'package:habitchi/features/habits/presentation/habit_list_cubit.dart';
import 'package:habitchi/features/habits/presentation/habit_list_page.dart';
import 'package:habitchi/features/home/presentation/home_page.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_cubit.dart';
import 'package:habitchi/features/onboarding/presentation/onboarding_page.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:habitchi/features/splash/presentation/splash_cubit.dart';
import 'package:habitchi/features/splash/presentation/splash_page.dart';
import 'package:habitchi/features/tracking/presentation/daily_tracking_cubit.dart';
import 'package:habitchi/shared/widgets/placeholder_page.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the application router with all feature-scoped Cubits in place.
GoRouter createAppRouter() {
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
    homeBuilder: (context, state) => BlocProvider(
      create: (_) => getIt<DailyTrackingCubit>(),
      child: const HomePage(),
    ),
    habitScopeBuilder: (context, state, child) =>
        BlocProvider(create: (_) => getIt<HabitListCubit>(), child: child),
    habitListBuilder: (context, state) => const HabitListPage(),
    habitCreateBuilder: (context, state) => BlocProvider(
      create: (_) => getIt<HabitEditorCubit>()..startCreate(),
      child: const HabitEditorPage(),
    ),
    habitDetailsBuilder: (context, state) =>
        HabitDetailsPage(id: state.pathParameters['id']!),
    habitEditBuilder: (context, state) {
      final id = state.pathParameters['id']!;
      return BlocProvider(
        create: (_) => getIt<HabitEditorCubit>()..startEdit(id),
        child: HabitEditorPage(id: id, edit: true),
      );
    },
    placeholderBuilder: (context, state) =>
        PlaceholderPage(title: routeTitle(state.matchedLocation)),
    observers: <NavigatorObserver>[appRouteObserver],
  ).create();
}
