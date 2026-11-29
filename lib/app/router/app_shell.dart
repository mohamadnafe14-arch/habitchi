import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom navigation shell shared by the main app destinations.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const List<String> _locations = <String>[
    '/home',
    '/habits',
    '/stats',
    '/profile',
  ];
  static const List<IconData> _icons = <IconData>[
    Icons.home_outlined,
    Icons.checklist_outlined,
    Icons.insights_outlined,
    Icons.person_outline,
  ];
  static const List<String> _labels = <String>[
    'Home',
    'Habits',
    'Stats',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final selected = _locations.indexOf(location);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: (index) => context.go(_locations[index]),
        destinations: [
          for (var i = 0; i < _labels.length; i++)
            NavigationDestination(icon: Icon(_icons[i]), label: _labels[i]),
        ],
      ),
    );
  }
}
