import 'package:habitchi/app/router/route_names.dart';
import 'package:material_ui/material_ui.dart';

/// One bottom-navigation destination in the main app shell.
class AppDestination {
  const AppDestination(this.path, this.label, this.icon);

  final String path;
  final String label;
  final IconData icon;
}

const List<AppDestination> appDestinations = <AppDestination>[
  AppDestination(RouteNames.home, 'Home', Icons.home_outlined),
  AppDestination(RouteNames.habits, 'Habits', Icons.checklist_outlined),
  AppDestination(RouteNames.stats, 'Stats', Icons.insights_outlined),
  AppDestination(RouteNames.profile, 'Profile', Icons.person_outline),
];
