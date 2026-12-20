import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';

/// Root scaffold hosting the three-tab bottom navigation bar.
class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.celebration_outlined, size: 28),
            selectedIcon: const Icon(Icons.celebration, size: 28),
            label: l10n.navFunctions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline, size: 28),
            selectedIcon: const Icon(Icons.people, size: 28),
            label: l10n.navPeople,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined, size: 28),
            selectedIcon: const Icon(Icons.settings, size: 28),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
