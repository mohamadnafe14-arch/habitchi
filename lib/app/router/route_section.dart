import 'package:habitchi/app/router/app_destination.dart';

/// Resolves a nested location to its top-level shell destination.
String routeSection(String location) {
  for (final destination in appDestinations) {
    if (location == destination.path ||
        location.startsWith('${destination.path}/')) {
      return destination.path;
    }
  }
  return appDestinations.first.path;
}
