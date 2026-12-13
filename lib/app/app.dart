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
            description:
                'Aquí se mostrarán tus afectaciones próximas y el resumen '
                'de cumplimiento.',
          ),
          ModulePlaceholder(
            icon: Icons.calendar_month_outlined,
            title: 'Calendario docente',
            description:
                'El calendario y sus filtros se incorporarán desde el '
                'módulo de planificación.',
          ),
          ModulePlaceholder(
            icon: Icons.category_outlined,
            title: 'Catálogos',
            description:
                'Aquí podrás administrar asignaturas, grupos, tipos de '
                'actividad y turnos.',
          ),
          ModulePlaceholder(
            icon: Icons.history,
            title: 'Historial',
            description:
                'Aquí quedarán las afectaciones y sus cambios de estado.',
          ),
        ],
      ),
    );
  }
}
