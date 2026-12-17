import 'package:flutter/material.dart';

/// Validaciones puras de los formularios de catálogos.
///
/// Se mantienen fuera de los widgets para poder probarlas sin interfaz y para
/// que cualquier pantalla reutilice exactamente las mismas reglas.
abstract final class CatalogValidators {
  static const int maxNameLength = 80;
  static const int maxCodeLength = 20;
  static const int maxDescriptionLength = 200;

  /// Valida el nombre obligatorio de cualquier catálogo.
  static String? requiredName(String? value, {String label = 'El nombre'}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '$label es obligatorio.';
    }
    if (text.length > maxNameLength) {
      return '$label no puede superar $maxNameLength caracteres.';
    }
    return null;
  }

  /// El código es opcional; si existe, se limita a caracteres seguros.
  static String? optionalCode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    if (text.length > maxCodeLength) {
      return 'El código no puede superar $maxCodeLength caracteres.';
    }
    if (!RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(text)) {
      return 'Usa solo letras, números, punto, guion o guion bajo.';
    }
    return null;
  }

  /// La descripción es opcional y tiene un límite razonable.
  static String? optionalDescription(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return null;
    }
    if (text.length > maxDescriptionLength) {
      return 'La descripción no puede superar $maxDescriptionLength caracteres.';
    }
    return null;
  }

  /// Valida que existan hora de inicio y de fin, con fin posterior al inicio.
  static String? shiftTimeRange({
    required TimeOfDay? start,
    required TimeOfDay? end,
  }) {
    if (start == null) {
      return 'Selecciona la hora de inicio.';
    }
    if (end == null) {
      return 'Selecciona la hora de fin.';
    }
    if (minutesOf(end) <= minutesOf(start)) {
      return 'La hora de fin debe ser posterior a la de inicio.';
    }
    return null;
  }

  /// Un turno debe aplicar al menos a un día.
  static String? requiredWeekdays(Set<int> days) {
    if (days.isEmpty) {
      return 'Selecciona al menos un día.';
    }
    return null;
  }

  static int minutesOf(TimeOfDay time) => time.hour * 60 + time.minute;

  static TimeOfDay timeOfMinutes(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
}
