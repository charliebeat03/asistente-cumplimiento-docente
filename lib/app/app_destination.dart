import 'package:flutter/material.dart';

/// Secciones principales del contenedor de navegación de DocenTrack.
enum AppDestination {
  home(label: 'Inicio', icon: Icons.home_outlined, selectedIcon: Icons.home),
  schedule(
    label: 'Calendario',
    icon: Icons.calendar_month_outlined,
    selectedIcon: Icons.calendar_month,
  ),
  catalogs(
    label: 'Catálogos',
    icon: Icons.category_outlined,
    selectedIcon: Icons.category,
  ),
  statistics(
    label: 'Estadísticas',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
  ),
  history(
    label: 'Historial',
    icon: Icons.history_outlined,
    selectedIcon: Icons.history,
  );

  const AppDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
