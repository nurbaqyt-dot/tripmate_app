import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import 'floating_nav_bar.dart';

/// Places a NavigationRail on expanded screens and a floating bar on phones.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    required this.body,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.appBar,
    this.floatingActionButton,
    super.key,
  });

  final Widget body;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final expanded = constraints.maxWidth > 840;
      return Scaffold(
        appBar: appBar,
        floatingActionButton: floatingActionButton,
        body: expanded
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                    labelType: NavigationRailLabelType.all,
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.luggage_outlined),
                        selectedIcon: Icon(Icons.luggage_rounded),
                        label: Text('Trips'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.explore_outlined),
                        selectedIcon: Icon(Icons.explore_rounded),
                        label: Text('Explore'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.cloud_outlined),
                        selectedIcon: Icon(Icons.cloud_rounded),
                        label: Text('Weather'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded),
                        label: Text('Profile'),
                      ),
                    ],
                  ),
                  VerticalDivider(
                    width: 1,
                    color: Theme.of(context).dividerColor,
                  ),
                  Expanded(child: body),
                ],
              )
            : body,
        bottomNavigationBar: expanded
            ? null
            : FloatingNavBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              ),
      );
    },
  );
}

/// Navigates between the four main sections without stacking duplicate pages.
void navigateToMainSection(BuildContext context, int index) {
  final route = switch (index) {
    0 => AppRoutes.trips,
    1 => AppRoutes.explore,
    2 => AppRoutes.weather,
    _ => AppRoutes.profile,
  };
  final currentRoute = ModalRoute.of(context)?.settings.name;
  if (currentRoute == route) return;
  Navigator.of(context).pushReplacementNamed(route);
}
