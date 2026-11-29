import 'package:habitchi/app/router/route_names.dart';

/// Pure redirect rules, kept separate from GoRouter state for easy testing.
abstract final class RouterRedirect {
  static String? resolve(String location, bool onboardingComplete) {
    if (location == RouteNames.splash) return null;
    if (!onboardingComplete && location != RouteNames.onboarding) {
      return RouteNames.onboarding;
    }
    if (onboardingComplete && location == RouteNames.onboarding) {
      return RouteNames.home;
    }
    return null;
  }
}
