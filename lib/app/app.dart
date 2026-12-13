import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'app_theme.dart';
import 'module_placeholder.dart';

/// Punto de composición de la aplicación.
///
/// Los placeholders se sustituirán por las pantallas reales de cada feature
/// cuando sus módulos sean integrados mediante PR.
class DocenTrackApp extends StatelessWidget {
  const DocenTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DocenTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AppShell(
        pages: const [
          ModulePlaceholder(
            icon: Icons.dashboard_outlined,
            title: 'Panel principal',
            description: 'Resumen de afectaciones y cumplimiento docente.',
          ),
          ModulePlaceholder(
            icon: Icons.calendar_month_outlined,
            title: 'Calendario docente',
            description: 'Planificación y consulta del calendario docente.',
          ),
          ModulePlaceholder(
            icon: Icons.category_outlined,
            title: 'Catálogos',
            description: 'Administración de catálogos docentes.',
          ),
          ModulePlaceholder(
            icon: Icons.history,
            title: 'Historial',
            description: 'Consulta de afectaciones y cambios de estado.',
          ),
        ],
      ),
    );
  }
}
