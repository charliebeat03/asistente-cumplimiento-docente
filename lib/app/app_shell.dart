import 'package:flutter/material.dart';

import 'app_destination.dart';

/// Contenedor común para las pantallas de los módulos.
///
/// Las páginas se inyectan desde la raíz para que la navegación no dependa
/// directamente de las implementaciones de cada integrante.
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
  Widget build(BuildContext context) {
    final destination = AppDestination.values[_selectedIndex];

    return Scaffold(
      appBar: AppBar(title: Text('DocenTrack · ${destination.label}')),
      body: IndexedStack(index: _selectedIndex, children: widget.pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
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
}
