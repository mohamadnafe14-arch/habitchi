import 'package:flutter_test/flutter_test.dart';
import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/app/router/router_redirect.dart';

void main() {
  group('RouterRedirect.resolve', () {
    test('keeps the splash route reachable during startup', () {
      expect(RouterRedirect.resolve(RouteNames.splash, false), isNull);
    });

    test('keeps the splash route reachable for returning users', () {
      expect(RouterRedirect.resolve(RouteNames.splash, true), isNull);
    });

    test('sends new users to onboarding', () {
      expect(
        RouterRedirect.resolve(RouteNames.home, false),
        RouteNames.onboarding,
      );
    });

    test('sends returning users away from onboarding', () {
      expect(
        RouterRedirect.resolve(RouteNames.onboarding, true),
        RouteNames.home,
      );
    });

    test('leaves valid destinations untouched', () {
      expect(RouterRedirect.resolve(RouteNames.home, true), isNull);
    });

    test('leaves nested habit routes untouched for returning users', () {
      expect(RouterRedirect.resolve(RouteNames.habitCreate, true), isNull);
    });
  });
}
