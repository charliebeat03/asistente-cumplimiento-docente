import 'package:flutter/material.dart';

import 'app_destination.dart';

/// Navegación principal persistente con destinos Material 3.
class AppShell extends StatefulWidget {
  const AppShell({
    required this.pages,
    this.initialDestination = AppDestination.home,
    super.key,
  }) : assert(pages.length == AppDestination.values.length);

  final List<Widget> pages;
  final AppDestination initialDestination;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialDestination.index;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: _selectedIndex, children: widget.pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: [
            for (final item in AppDestination.values)
              NavigationDestination(
                icon: Icon(item.icon),
                selectedIcon: Icon(item.selectedIcon),
                label: item.label,
              ),
          ],
        ),
      );
}
