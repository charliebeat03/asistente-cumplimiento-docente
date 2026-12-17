import 'package:flutter/material.dart';

import '../../app/docentrack_mark.dart';

import 'data/catalogs_store.dart';
import 'models/catalog_models.dart';
import 'widgets/catalog_entry_form.dart';
import 'widgets/catalog_states.dart';
import 'widgets/teaching_shift_form.dart';

/// Pantalla principal del módulo de catálogos.
///
/// Consume [CatalogsStore], una abstracción independiente de SQLite/Drift.
/// Hoy recibe la fuente temporal de demostración; cuando Iván publique sus
/// repositorios, Carlos conectará un adaptador y esta pantalla no cambiará.
class CatalogsPage extends StatelessWidget {
  const CatalogsPage({super.key, required this.store});

  final CatalogsStore store;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: CatalogKind.values.length + 1,
      child: Scaffold(
        appBar: docenTrackAppBar(
          'Catálogos',
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              for (final kind in CatalogKind.values)
                Tab(text: kind.pluralLabel),
              const Tab(text: 'Turnos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            for (final kind in CatalogKind.values)
              _CatalogEntriesTab(store: store, kind: kind),
            _ShiftsTab(store: store),
          ],
        ),
      ),
    );
  }
}

class _CatalogEntriesTab extends StatefulWidget {
  const _CatalogEntriesTab({required this.store, required this.kind});

  final CatalogsStore store;
  final CatalogKind kind;

  @override
  State<_CatalogEntriesTab> createState() => _CatalogEntriesTabState();
}

class _CatalogEntriesTabState extends State<_CatalogEntriesTab> {
  late Stream<List<CatalogEntry>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = widget.store.watchEntries(
      widget.kind,
      includeInactive: true,
    );
  }

  void _reload() {
    setState(() {
      _stream = widget.store.watchEntries(
        widget.kind,
        includeInactive: true,
      );
    });
  }

  Future<void> _openForm({CatalogEntry? initial}) async {
    final result = await showCatalogEntryForm(
      context,
      kind: widget.kind,
      initial: initial,
    );
    if (result == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    await _runWrite(context, () => widget.store.saveEntry(result));
  }

  Future<void> _toggleActive(CatalogEntry entry) async {
    if (entry.isActive) {
      final confirmed = await _confirmDeactivate(
        context,
        name: entry.name,
        kindLabel: widget.kind.singularLabel.toLowerCase(),
      );
      if (!confirmed) {
        return;
      }
      if (!mounted) {
        return;
      }
    }
    await _runWrite(
      context,
      () => widget.store.setEntryActive(entry.id, !entry.isActive),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    return StreamBuilder<List<CatalogEntry>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return CatalogErrorState(
            message: 'No se pudieron cargar los datos del catálogo.',
            onRetry: _reload,
          );
        }
        if (!snapshot.hasData) {
          return const CatalogLoadingState();
        }
        final entries = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _SectionHeader(
              title: kind.pluralLabel,
              subtitle: '${entries.length} registro(s)',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: Text('Añadir ${kind.singularLabel.toLowerCase()}'),
            ),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              CatalogEmptyState(
                icon: Icons.inbox_outlined,
                title: 'Sin ${kind.pluralLabel.toLowerCase()}',
                message: 'Aún no hay registros. Usa el botón para crear '
                    'el primero.',
                actionLabel: 'Añadir ahora',
                onAction: () => _openForm(),
              )
            else
              for (final entry in entries)
                _CatalogEntryCard(
                  entry: entry,
                  onEdit: () => _openForm(initial: entry),
                  onToggleActive: () => _toggleActive(entry),
                ),
          ],
        );
      },
    );
  }
}

class _ShiftsTab extends StatefulWidget {
  const _ShiftsTab({required this.store});

  final CatalogsStore store;

  @override
  State<_ShiftsTab> createState() => _ShiftsTabState();
}

class _ShiftsTabState extends State<_ShiftsTab> {
  late Stream<List<TeachingShiftEntry>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = widget.store.watchShifts(includeInactive: true);
  }

  void _reload() {
    setState(() {
      _stream = widget.store.watchShifts(includeInactive: true);
    });
  }

  Future<void> _openForm({TeachingShiftEntry? initial}) async {
    final result = await showTeachingShiftForm(context, initial: initial);
    if (result == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    await _runWrite(context, () => widget.store.saveShift(result));
  }

  Future<void> _toggleActive(TeachingShiftEntry shift) async {
    if (shift.isActive) {
      final confirmed = await _confirmDeactivate(
        context,
        name: shift.name,
        kindLabel: 'turno',
      );
      if (!confirmed) {
        return;
      }
      if (!mounted) {
        return;
      }
    }
    await _runWrite(
      context,
      () => widget.store.setShiftActive(shift.id, !shift.isActive),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TeachingShiftEntry>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return CatalogErrorState(
            message: 'No se pudieron cargar los turnos.',
            onRetry: _reload,
          );
        }
        if (!snapshot.hasData) {
          return const CatalogLoadingState();
        }
        final shifts = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _SectionHeader(
              title: 'Turnos',
              subtitle: '${shifts.length} turno(s)',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Añadir turno'),
            ),
            const SizedBox(height: 16),
            if (shifts.isEmpty)
              CatalogEmptyState(
                icon: Icons.schedule,
                title: 'Sin turnos',
                message: 'Configura los horarios que usas en tu jornada.',
                actionLabel: 'Añadir turno',
                onAction: () => _openForm(),
              )
            else
              for (final shift in shifts)
                _ShiftCard(
                  shift: shift,
                  onEdit: () => _openForm(initial: shift),
                  onToggleActive: () => _toggleActive(shift),
                ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Ejecuta una escritura del store y avisa si falla, sin romper la pantalla.
///
/// Los errores de lectura los muestra `CatalogErrorState`; este ayudante cubre
/// las escrituras (guardar o cambiar de estado).
Future<void> _runWrite(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } on Exception {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo guardar el cambio.')),
    );
  }
}

/// Pide confirmación antes de desactivar un registro de referencia.
///
/// Desactivar no borra el dato, pero lo oculta de los listados; se pide
/// confirmación para evitar toques accidentales.
Future<bool> _confirmDeactivate(
  BuildContext context, {
  required String name,
  required String kindLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text('¿Desactivar $kindLabel?'),
        content: Text(
          '«$name» dejará de aparecer entre los registros activos, '
          'pero no se eliminará.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Desactivar'),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

class _CatalogEntryCard extends StatelessWidget {
  const _CatalogEntryCard({
    required this.entry,
    required this.onEdit,
    required this.onToggleActive,
  });

  final CatalogEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  IconData get _icon => switch (entry.kind) {
        CatalogKind.subject => Icons.menu_book_outlined,
        CatalogKind.group => Icons.groups_outlined,
        CatalogKind.activityType => Icons.category_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = [
      if (entry.code != null) 'Código ${entry.code}',
      if (entry.description != null) entry.description!,
      if (!entry.isActive) 'Inactiva',
    ].join(' · ');
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(_icon, color: theme.colorScheme.onPrimaryContainer),
        ),
        title: Text(entry.name),
        subtitle: details.isEmpty ? null : Text(details),
        trailing: PopupMenuButton<String>(
          tooltip: 'Acciones de ${entry.name}',
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else {
              onToggleActive();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Editar')),
            PopupMenuItem(
              value: 'toggle',
              child: Text(entry.isActive ? 'Desactivar' : 'Activar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({
    required this.shift,
    required this.onEdit,
    required this.onToggleActive,
  });

  final TeachingShiftEntry shift;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = [
      shift.scheduleLabel,
      'Días ${shift.weekdaysLabel}',
      if (!shift.isActive) 'Inactivo',
    ].join(' · ');
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.schedule,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(shift.name),
        subtitle: Text(details),
        trailing: PopupMenuButton<String>(
          tooltip: 'Acciones de ${shift.name}',
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else {
              onToggleActive();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Editar')),
            PopupMenuItem(
              value: 'toggle',
              child: Text(shift.isActive ? 'Desactivar' : 'Activar'),
            ),
          ],
        ),
      ),
    );
  }
}
