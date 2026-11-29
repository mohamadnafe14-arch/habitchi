import 'package:habitchi/app/router/route_names.dart';

/// Human-readable titles for the M0 placeholder destinations.
String routeTitle(String location) {
  return switch (location) {
    RouteNames.habits => 'Habits',
    RouteNames.stats => 'Stats',
    RouteNames.profile => 'Profile',
    _ => 'Habitchi',
  };
}
