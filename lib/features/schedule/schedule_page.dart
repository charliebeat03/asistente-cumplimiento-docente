import 'package:flutter/material.dart';

import '../../app/docentrack_mark.dart';
import '../../core/domain/activity_status.dart';
import '../../data/models/activity_models.dart';
import '../../data/repositories/teaching_activity_repository.dart';
import '../activity/activity_evidence_page.dart';
import '../activity/activity_form_page.dart';
import '../catalogs/data/catalogs_store.dart';
import '../notifications/local_notification_service.dart';

/// Calendario conectado al repositorio SQLite. Los cambios de resultado se
/// registran explícitamente y quedan auditados en el historial.
class SchedulePage extends StatefulWidget {
  const SchedulePage(
      {super.key,
      required this.repository,
      this.catalogs,
      required this.notifications});

  final TeachingActivityRepository repository;
  final CatalogsStore? catalogs;
  final LocalNotificationService notifications;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _month = DateTime(today.year, today.month);
    _selected = DateTime(today.year, today.month, today.day);
  }

  @override
  Widget build(BuildContext context) {
    final from = DateTime(_month.year, _month.month);
    final to = DateTime(_month.year, _month.month + 1);
    return Scaffold(
      appBar: docenTrackAppBar('Calendario docente'),
      floatingActionButton: widget.catalogs == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ActivityFormPage(
                    repository: widget.repository,
                    catalogs: widget.catalogs!,
                    notifications: widget.notifications,
                  ),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Nueva actividad'),
            ),
      body: StreamBuilder<List<TeachingActivity>>(
        stream: widget.repository.watchRange(from, to),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('No se pudo cargar el calendario.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snapshot.data!;
          final selected = all
              .where((activity) =>
                  activity.plannedStart.year == _selected.year &&
                  activity.plannedStart.month == _selected.month &&
                  activity.plannedStart.day == _selected.day)
              .toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Mes anterior',
                            onPressed: () => _moveMonth(-1),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Text(
                              _monthLabel(_month),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Mes siguiente',
                            onPressed: () => _moveMonth(1),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Expanded(child: Center(child: Text('L'))),
                          Expanded(child: Center(child: Text('M'))),
                          Expanded(child: Center(child: Text('X'))),
                          Expanded(child: Center(child: Text('J'))),
                          Expanded(child: Center(child: Text('V'))),
                          Expanded(child: Center(child: Text('S'))),
                          Expanded(child: Center(child: Text('D'))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _CalendarGrid(
                        month: _month,
                        selected: _selected,
                        activityDays: all
                            .map((activity) => DateTime(
                                  activity.plannedStart.year,
                                  activity.plannedStart.month,
                                  activity.plannedStart.day,
                                ))
                            .toSet(),
                        onSelect: (day) => setState(() => _selected = day),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Actividades del ' + _dateLabel(_selected),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (selected.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child:
                        Text('No hay actividades registradas para este día.'),
                  ),
                )
              else
                for (final activity in selected)
                  _ActivityCard(
                    activity: activity,
                    onReport: () => _reportOutcome(activity),
                    onEdit: widget.catalogs == null
                        ? null
                        : () => _editActivity(activity),
                    onCancel: () => _cancelActivity(activity),
                  ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editActivity(TeachingActivity activity) async {
    final catalogs = widget.catalogs;
    if (catalogs == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActivityFormPage(
          repository: widget.repository,
          catalogs: catalogs,
          notifications: widget.notifications,
          initialActivity: activity,
        ),
      ),
    );
  }

  Future<void> _cancelActivity(TeachingActivity activity) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _CancelReasonDialog(),
    );
    if (reason == null || !mounted) return;
    try {
      await widget.repository.cancel(
        activity.id,
        reason: reason.isEmpty ? 'Cancelada por el profesor.' : reason,
      );
      await _cancelReminder(activity.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Actividad cancelada y registrada en el historial.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo cancelar: $error')),
      );
    }
  }

  /// La escritura en SQLite ya quedó registrada; el aviso local es secundario.
  Future<void> _cancelReminder(String activityId) async {
    try {
      await widget.notifications.cancelActivity(activityId);
    } catch (error) {
      debugPrint('No se pudo cancelar el recordatorio: $error');
    }
  }

  Future<void> _reportOutcome(TeachingActivity activity) async {
    final executed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Declarar resultado'),
        content: const Text(
          '¿La actividad docente se ejecutó? Si se ejecutó, se solicitará la ubicación GPS y podrás adjuntar una fotografía opcional.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, null),
            child: const Text('Cancelar'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('No se ejecutó'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sí, se ejecutó'),
          ),
        ],
      ),
    );
    if (executed == null || !mounted) return;
    if (executed) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ActivityEvidencePage(
            activity: activity,
            repository: widget.repository,
            notifications: widget.notifications,
          ),
        ),
      );
      return;
    }
    try {
      await widget.repository.recordReportedOutcome(
        activity.id,
        wasExecuted: false,
      );
      await _cancelReminder(activity.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Declaración guardada en el historial.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: ' + error.toString())),
      );
    }
  }

  void _moveMonth(int amount) {
    setState(() {
      _month = DateTime(_month.year, _month.month + amount);
      if (_selected.year != _month.year || _selected.month != _month.month) {
        _selected = DateTime(_month.year, _month.month);
      }
    });
  }

  String _monthLabel(DateTime date) {
    const names = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return names[date.month - 1] + ' ' + date.year.toString();
  }

  String _dateLabel(DateTime date) =>
      date.day.toString().padLeft(2, '0') +
      '/' +
      date.month.toString().padLeft(2, '0') +
      '/' +
      date.year.toString();
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.onReport,
    required this.onEdit,
    required this.onCancel,
  });

  final TeachingActivity activity;
  final VoidCallback onReport;
  final VoidCallback? onEdit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final terminal = activity.status == ActivityStatus.completedOnTime ||
        activity.status == ActivityStatus.completedLate ||
        activity.status == ActivityStatus.notExecuted ||
        activity.status == ActivityStatus.cancelled;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.event_note_outlined),
        title: Text('Asignatura: ' + activity.subjectId),
        subtitle: Text(
          activity.plannedStart.hour.toString().padLeft(2, '0') +
              ':' +
              activity.plannedStart.minute.toString().padLeft(2, '0') +
              ' · Grupo: ' +
              activity.groupId +
              ' · ' +
              activity.status.label,
        ),
        trailing: terminal
            ? const Icon(Icons.verified_outlined)
            : PopupMenuButton<String>(
                tooltip: 'Acciones de la actividad',
                onSelected: (value) {
                  if (value == 'edit') onEdit?.call();
                  if (value == 'report') onReport();
                  if (value == 'cancel') onCancel();
                },
                itemBuilder: (context) => [
                  if (onEdit != null)
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Editar'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'report',
                    child: ListTile(
                      leading: Icon(Icons.fact_check_outlined),
                      title: Text('Declarar resultado'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'cancel',
                    child: ListTile(
                      leading: Icon(Icons.cancel_outlined),
                      title: Text('Cancelar actividad'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Diálogo con su propio ciclo de vida para el motivo de cancelación.
///
/// El controlador se libera cuando el diálogo termina de desmontarse y no en
/// cuanto `showDialog` devuelve el valor, para no usarlo durante la animación
/// de salida.
class _CancelReasonDialog extends StatefulWidget {
  const _CancelReasonDialog();

  @override
  State<_CancelReasonDialog> createState() => _CancelReasonDialogState();
}

class _CancelReasonDialogState extends State<_CancelReasonDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Cancelar actividad'),
        content: TextField(
          controller: _reasonController,
          maxLength: 240,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Motivo (opcional)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, _reasonController.text.trim()),
            child: const Text('Confirmar cancelación'),
          ),
        ],
      );
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.selected,
    required this.activityDays,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final Set<DateTime> activityDays;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final offset = DateTime(month.year, month.month).weekday - 1;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final cells = ((offset + count + 6) ~/ 7) * 7;
    final colors = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemBuilder: (context, index) {
        final number = index - offset + 1;
        if (number < 1 || number > count) return const SizedBox.shrink();
        final date = DateTime(month.year, month.month, number);
        final active = date.year == selected.year &&
            date.month == selected.month &&
            date.day == selected.day;
        final hasActivities = activityDays.contains(date);
        return Semantics(
          button: true,
          selected: active,
          label: 'Día ' + number.toString(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onSelect(date),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? colors.primary : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    number.toString(),
                    style: TextStyle(
                      color: active ? colors.onPrimary : colors.onSurface,
                      fontWeight: active ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  if (hasActivities)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: active ? colors.onPrimary : colors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
