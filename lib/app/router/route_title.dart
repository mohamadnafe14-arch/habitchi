import 'package:habitchi/app/router/route_names.dart';
import 'package:habitchi/app/router/route_section.dart';

/// Human-readable titles for top-level destinations, including nested routes.
String routeTitle(String location) {
  return switch (routeSection(location)) {
    RouteNames.habits => 'Habits',
    RouteNames.stats => 'Stats',
    RouteNames.profile => 'Profile',
    _ => 'Habitchi',
  };
}
