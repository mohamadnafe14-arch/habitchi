import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/app_shell.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/app/router/router_redirect.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the single GoRouter instance used by the application.
class AppRouter {
  AppRouter({
    required this.settings,
    required this.splashBuilder,
    required this.onboardingBuilder,
    required this.homeBuilder,
    required this.habitScopeBuilder,
    required this.habitListBuilder,
    required this.habitCreateBuilder,
    required this.habitDetailsBuilder,
    required this.habitEditBuilder,
    required this.placeholderBuilder,
    this.observers = const <NavigatorObserver>[],
  });

  final SettingsRepository settings;
  final GoRouterWidgetBuilder splashBuilder;
  final GoRouterWidgetBuilder onboardingBuilder;
  final GoRouterWidgetBuilder homeBuilder;
  final Widget Function(BuildContext, GoRouterState, Widget) habitScopeBuilder;
  final GoRouterWidgetBuilder habitListBuilder;
  final GoRouterWidgetBuilder habitCreateBuilder;
  final GoRouterWidgetBuilder habitDetailsBuilder;
  final GoRouterWidgetBuilder habitEditBuilder;
  final GoRouterWidgetBuilder placeholderBuilder;
  final List<NavigatorObserver> observers;

  GoRouter create() {
    return GoRouter(
      initialLocation: RouteNames.splash,
      observers: observers,
      redirect: (context, state) async {
        if (state.matchedLocation == RouteNames.splash) return null;
        final result = await settings.read();
        return result.fold(
          (_) => RouteNames.splash,
          (settings) => RouterRedirect.resolve(
            state.matchedLocation,
            settings.onboardingComplete,
          ),
        );
      },
      routes: <RouteBase>[
        GoRoute(path: RouteNames.splash, builder: splashBuilder),
        GoRoute(path: RouteNames.onboarding, builder: onboardingBuilder),
        ShellRoute(
          builder: (context, state, child) => AppShell(child: child),
          routes: <RouteBase>[
            GoRoute(path: RouteNames.home, builder: homeBuilder),
            ShellRoute(
              builder: habitScopeBuilder,
              routes: <RouteBase>[
                GoRoute(path: RouteNames.habits, builder: habitListBuilder),
                GoRoute(
                  path: RouteNames.habitCreate,
                  builder: habitCreateBuilder,
                ),
                GoRoute(
                  path: RouteNames.habitDetails,
                  builder: habitDetailsBuilder,
                  routes: <RouteBase>[
                    GoRoute(path: 'edit', builder: habitEditBuilder),
                  ],
                ),
              ],
            ),
            GoRoute(path: RouteNames.stats, builder: placeholderBuilder),
            GoRoute(path: RouteNames.profile, builder: placeholderBuilder),
          ],
        ),
      ],
      errorBuilder: placeholderBuilder,
    );
  }
}
