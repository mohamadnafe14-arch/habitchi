import 'package:go_router/go_router.dart';
import 'package:habitchi/app/router/app_destination.dart';
import 'package:habitchi/app/router/route_section.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom navigation shell shared by the main app destinations.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final section = routeSection(GoRouterState.of(context).matchedLocation);
    final selected = appDestinations.indexWhere((item) => item.path == section);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: (index) =>
            context.go(appDestinations[index].path),
        destinations: [
          for (final destination in appDestinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}
