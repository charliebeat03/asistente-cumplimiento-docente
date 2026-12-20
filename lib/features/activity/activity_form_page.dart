import 'package:flutter/material.dart';

import '../../app/docentrack_mark.dart';
import '../../core/domain/activity_status.dart';
import '../../data/models/activity_models.dart';
import '../../data/repositories/teaching_activity_repository.dart';
import '../catalogs/data/catalogs_store.dart';
import '../catalogs/models/catalog_models.dart';
import '../notifications/local_notification_service.dart';

/// Formulario de alta y edición conectado a catálogos y persistencia SQLite.
class ActivityFormPage extends StatefulWidget {
  const ActivityFormPage({
    super.key,
    required this.repository,
    required this.catalogs,
    required this.notifications,
    this.initialActivity,
  });

  final TeachingActivityRepository repository;
  final CatalogsStore catalogs;
  final LocalNotificationService notifications;
  final TeachingActivity? initialActivity;

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  late final Future<_CatalogOptions> _optionsFuture;
  late DateTime _date;
  late TimeOfDay _time;
  String? _subjectId;
  String? _groupId;
  String? _typeId;
  String? _shiftId;
  bool _saving = false;

  bool get _editing => widget.initialActivity != null;

  @override
  void initState() {
    super.initState();
    final activity = widget.initialActivity;
    _date = activity?.plannedStart ?? DateTime.now();
    _time = activity == null
        ? TimeOfDay.now()
        : TimeOfDay.fromDateTime(activity.plannedStart);
    _description.text = activity?.description ?? '';
    _subjectId = activity?.subjectId;
    _groupId = activity?.groupId;
    _typeId = activity?.activityTypeId;
    _shiftId = activity?.shiftId;
    _optionsFuture = _loadOptions();
  }

  Future<_CatalogOptions> _loadOptions() async {
    final values = await Future.wait<Object>([
      widget.catalogs.watchEntries(CatalogKind.subject).first,
      widget.catalogs.watchEntries(CatalogKind.group).first,
      widget.catalogs.watchEntries(CatalogKind.activityType).first,
      widget.catalogs.watchShifts().first,
    ]);
    final options = _CatalogOptions(
      subjects: values[0] as List<CatalogEntry>,
      groups: values[1] as List<CatalogEntry>,
      types: values[2] as List<CatalogEntry>,
      shifts: values[3] as List<TeachingShiftEntry>,
    );
    if (_subjectId == null ||
        !options.subjects.any((item) => item.id == _subjectId)) {
      _subjectId = options.subjects.isEmpty ? null : options.subjects.first.id;
    }
    if (_groupId == null ||
        !options.groups.any((item) => item.id == _groupId)) {
      _groupId = options.groups.isEmpty ? null : options.groups.first.id;
    }
    if (_typeId == null || !options.types.any((item) => item.id == _typeId)) {
      _typeId = options.types.isEmpty ? null : options.types.first.id;
    }
    if (_shiftId != null &&
        !options.shifts.any((item) => item.id == _shiftId)) {
      _shiftId = null;
    }
    return options;
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            docenTrackAppBar(_editing ? 'Editar actividad' : 'Nueva actividad'),
        body: FutureBuilder<_CatalogOptions>(
          future: _optionsFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text('No se pudieron cargar los catálogos.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final options = snapshot.data!;
            if (options.subjects.isEmpty ||
                options.groups.isEmpty ||
                options.types.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Antes de crear actividades, registra al menos una asignatura, un grupo y un tipo de actividad en Catálogos.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  DropdownButtonFormField<String>(
                    value: _subjectId,
                    decoration: const InputDecoration(
                        labelText: 'Asignatura', border: OutlineInputBorder()),
                    items: [
                      for (final item in options.subjects)
                        DropdownMenuItem(value: item.id, child: Text(item.name))
                    ],
                    onChanged: (value) => setState(() => _subjectId = value),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _groupId,
                    decoration: const InputDecoration(
                        labelText: 'Grupo', border: OutlineInputBorder()),
                    items: [
                      for (final item in options.groups)
                        DropdownMenuItem(value: item.id, child: Text(item.name))
                    ],
                    onChanged: (value) => setState(() => _groupId = value),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _typeId,
                    decoration: const InputDecoration(
                        labelText: 'Tipo de actividad',
                        border: OutlineInputBorder()),
                    items: [
                      for (final item in options.types)
                        DropdownMenuItem(value: item.id, child: Text(item.name))
                    ],
                    onChanged: (value) => setState(() => _typeId = value),
                  ),
                  if (options.shifts.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String?>(
                      value: _shiftId,
                      decoration: const InputDecoration(
                          labelText: 'Turno (opcional)',
                          border: OutlineInputBorder()),
                      items: [
                        const DropdownMenuItem<String?>(
                            value: null, child: Text('Sin turno asignado')),
                        for (final item in options.shifts)
                          DropdownMenuItem<String?>(
                              value: item.id,
                              child:
                                  Text(item.name + ' · ' + item.scheduleLabel)),
                      ],
                      onChanged: (value) => setState(() => _shiftId = value),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Fecha'),
                    subtitle: Text(_dateLabel(_date)),
                    trailing: TextButton(
                        onPressed: _pickDate, child: const Text('Cambiar')),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: const Text('Hora de inicio'),
                    subtitle: Text(_time.format(context)),
                    trailing: TextButton(
                        onPressed: _pickTime, child: const Text('Cambiar')),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _description,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Descripción (opcional)',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _saving ? null : () => _save(),
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save_outlined),
                    label: Text(
                        _editing ? 'Guardar cambios' : 'Guardar actividad'),
                  ),
                ],
              ),
            );
          },
        ),
      );

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (value != null) setState(() => _date = value);
  }

  Future<void> _pickTime() async {
    final value = await showTimePicker(context: context, initialTime: _time);
    if (value != null) setState(() => _time = value);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_subjectId == null || _groupId == null || _typeId == null) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final start =
        DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    final previous = widget.initialActivity;
    var activity = TeachingActivity(
      id: previous?.id ?? '',
      plannedStart: start,
      plannedEnd: previous?.plannedEnd,
      subjectId: _subjectId!,
      groupId: _groupId!,
      activityTypeId: _typeId!,
      shiftId: _shiftId,
      description:
          _description.text.trim().isEmpty ? null : _description.text.trim(),
      status: previous?.status ?? ActivityStatus.scheduled,
      createdAt: previous?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      if (previous == null) {
        final id = await widget.repository.create(activity);
        activity = TeachingActivity(
          id: id,
          plannedStart: activity.plannedStart,
          plannedEnd: activity.plannedEnd,
          subjectId: activity.subjectId,
          groupId: activity.groupId,
          activityTypeId: activity.activityTypeId,
          shiftId: activity.shiftId,
          description: activity.description,
          status: activity.status,
          createdAt: activity.createdAt,
          updatedAt: activity.updatedAt,
        );
      } else {
        await widget.repository.update(activity);
      }
      await _scheduleReminder(activity, requestPermission: previous == null);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: ' + error.toString())),
      );
    }
  }

  /// El guardado en SQLite ya se completó; un fallo del aviso local no debe
  /// presentar la operación como fallida ni provocar un alta duplicada.
  Future<void> _scheduleReminder(
    TeachingActivity activity, {
    required bool requestPermission,
  }) async {
    try {
      await widget.notifications.scheduleActivityReminder(
        activity,
        requestPermission: requestPermission,
      );
    } catch (error) {
      debugPrint('No se pudo programar el recordatorio: $error');
    }
  }

  String _dateLabel(DateTime date) =>
      date.day.toString().padLeft(2, '0') +
      '/' +
      date.month.toString().padLeft(2, '0') +
      '/' +
      date.year.toString();
}

class _CatalogOptions {
  const _CatalogOptions({
    required this.subjects,
    required this.groups,
    required this.types,
    required this.shifts,
  });

  final List<CatalogEntry> subjects;
  final List<CatalogEntry> groups;
  final List<CatalogEntry> types;
  final List<TeachingShiftEntry> shifts;
}
