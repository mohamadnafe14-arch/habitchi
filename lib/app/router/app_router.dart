import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/app_shell.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/app/router/router_redirect.dart';
import 'package:habitchi/features/settings/data/settings_repository.dart';

/// Builds the single GoRouter instance used by the application.
class AppRouter {
  AppRouter({
    required this.settings,
    required this.splashBuilder,
    required this.onboardingBuilder,
    required this.homeBuilder,
    required this.placeholderBuilder,
  });

  final SettingsRepository settings;
  final GoRouterWidgetBuilder splashBuilder;
  final GoRouterWidgetBuilder onboardingBuilder;
  final GoRouterWidgetBuilder homeBuilder;
  final GoRouterWidgetBuilder placeholderBuilder;

  GoRouter create() {
    return GoRouter(
      initialLocation: RouteNames.splash,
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
            GoRoute(path: RouteNames.habits, builder: placeholderBuilder),
            GoRoute(path: RouteNames.stats, builder: placeholderBuilder),
            GoRoute(path: RouteNames.profile, builder: placeholderBuilder),
          ],
        ),
      ],
      errorBuilder: placeholderBuilder,
    );
  }
}
