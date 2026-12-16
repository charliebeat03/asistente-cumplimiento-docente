import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../validation/catalog_validators.dart';

/// Abre el formulario de turnos como hoja inferior.
Future<TeachingShiftEntry?> showTeachingShiftForm(
  BuildContext context, {
  TeachingShiftEntry? initial,
}) {
  return showModalBottomSheet<TeachingShiftEntry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: TeachingShiftForm(initial: initial),
      );
    },
  );
}

/// Formulario de turno: nombre, hora de inicio/fin y días aplicables.
///
/// Los horarios son configurables por el profesor; no están codificados como
/// universales. La hora de fin debe ser posterior a la de inicio.
class TeachingShiftForm extends StatefulWidget {
  const TeachingShiftForm({super.key, this.initial});

  final TeachingShiftEntry? initial;

  @override
  State<TeachingShiftForm> createState() => _TeachingShiftFormState();
}

class _TeachingShiftFormState extends State<TeachingShiftForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final Set<int> _weekdays;
  TimeOfDay? _start;
  TimeOfDay? _end;
  String? _scheduleError;
  String? _weekdayError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name);
    _start = initial == null
        ? null
        : CatalogValidators.timeOfMinutes(initial.startMinutes);
    _end = initial == null
        ? null
        : CatalogValidators.timeOfMinutes(initial.endMinutes);
    _weekdays = initial == null ? <int>{} : Set<int>.of(initial.weekdays);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.initial != null;
    final startLabel = _start == null
        ? 'Inicio'
        : 'Inicio ${formatMinutes(CatalogValidators.minutesOf(_start!))}';
    final endLabel = _end == null
        ? 'Fin'
        : 'Fin ${formatMinutes(CatalogValidators.minutesOf(_end!))}';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Editar turno' : 'Añadir turno',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nombre *'),
                validator: (value) =>
                    CatalogValidators.requiredName(value, label: 'El turno'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(isStart: true),
                      icon: const Icon(Icons.schedule),
                      label: Text(startLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(isStart: false),
                      icon: const Icon(Icons.schedule_outlined),
                      label: Text(endLabel),
                    ),
                  ),
                ],
              ),
              if (_scheduleError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _scheduleError!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text('Días', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (var day = 1; day <= 7; day++)
                    FilterChip(
                      label: Text(weekdayLabels[day - 1]),
                      selected: _weekdays.contains(day),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _weekdays.add(day);
                          } else {
                            _weekdays.remove(day);
                          }
                          _weekdayError = null;
                        });
                      },
                    ),
                ],
              ),
              if (_weekdayError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _weekdayError!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Guardar'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickTime({required bool isStart}) async {
    final fallback = CatalogValidators.timeOfMinutes(
      isStart ? 7 * 60 : 12 * 60,
    );
    final current = (isStart ? _start : _end) ?? fallback;
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
    );
    if (picked == null) {
      return;
    }
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
      _scheduleError = null;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final scheduleError = CatalogValidators.shiftTimeRange(
      start: _start,
      end: _end,
    );
    final weekdayError = CatalogValidators.requiredWeekdays(_weekdays);
    if (scheduleError != null || weekdayError != null) {
      setState(() {
        _scheduleError = scheduleError;
        _weekdayError = weekdayError;
      });
      return;
    }
    final initial = widget.initial;
    Navigator.of(context).pop(
      TeachingShiftEntry(
        id: initial?.id ?? 'local-${DateTime.now().microsecondsSinceEpoch}',
        name: _nameController.text.trim(),
        startMinutes: CatalogValidators.minutesOf(_start!),
        endMinutes: CatalogValidators.minutesOf(_end!),
        weekdays: Set<int>.of(_weekdays),
        isActive: initial?.isActive ?? true,
      ),
    );
  }
}
