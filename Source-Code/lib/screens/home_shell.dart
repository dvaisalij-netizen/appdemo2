import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../state/app_state.dart';
import 'buildings_screen.dart';
import 'dashboard_screen.dart';
import 'floor_map_screen.dart';
import 'plans_screen.dart';
import 'settings_screen.dart';

/// Primary navigation shell routing between EvacuationFlow's five screens.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _titles = <String>[
    AppConstants.appName,
    'Buildings',
    'Floor Map',
    'Evacuation Plans',
    'Settings',
  ];

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.dashboard_outlined),
      selectedIcon: Icon(Icons.dashboard),
      label: 'Dashboard',
    ),
    NavigationDestination(
      icon: Icon(Icons.apartment_outlined),
      selectedIcon: Icon(Icons.apartment),
      label: 'Buildings',
    ),
    NavigationDestination(
      icon: Icon(Icons.map_outlined),
      selectedIcon: Icon(Icons.map),
      label: 'Floor Map',
    ),
    NavigationDestination(
      icon: Icon(Icons.route_outlined),
      selectedIcon: Icon(Icons.route),
      label: 'Plans',
    ),
    NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  static const _screens = <Widget>[
    DashboardScreen(),
    BuildingsScreen(),
    FloorMapScreen(),
    PlansScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final currentIndex = state.selectedTabIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[currentIndex]),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: () {
              final next = state.themeMode == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
              state.setThemeMode(next);
            },
            icon: Icon(
              state.themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        destinations: _destinations,
        onDestinationSelected: state.setTabIndex,
      ),
    );
  }
}
