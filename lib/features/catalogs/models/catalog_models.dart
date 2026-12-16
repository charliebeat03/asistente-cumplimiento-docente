import 'package:flutter/foundation.dart';

/// Catálogos de datos de referencia que administra este módulo.
///
/// Los campos siguen `docs/database/contratos-repositorios.md`: nombre
/// obligatorio y código/descripción opcionales. No se inventan campos.
enum CatalogKind {
  subject('Asignatura', 'Asignaturas'),
  group('Grupo', 'Grupos'),
  activityType('Tipo de actividad', 'Tipos de actividad');

  const CatalogKind(this.singularLabel, this.pluralLabel);

  final String singularLabel;
  final String pluralLabel;

  /// Solo las asignaturas usan código en el contrato aprobado.
  bool get supportsCode => this == CatalogKind.subject;

  /// Grupos y tipos de actividad usan descripción opcional.
  bool get supportsDescription => this != CatalogKind.subject;
}

/// Entrada de catálogo para la interfaz.
///
/// Es un **modelo de presentación**: la fuente definitiva serán las entidades
/// de `lib/data` que publique Iván. El adaptador de composición (Carlos) las
/// mapeará a este tipo, por lo que las pantallas no dependen de Drift.
@immutable
class CatalogEntry {
  const CatalogEntry({
    required this.id,
    required this.kind,
    required this.name,
    this.code,
    this.description,
    this.isActive = true,
  });

  final String id;
  final CatalogKind kind;
  final String name;
  final String? code;
  final String? description;
  final bool isActive;

  CatalogEntry copyWith({
    String? id,
    CatalogKind? kind,
    String? name,
    String? code,
    String? description,
    bool? isActive,
  }) {
    return CatalogEntry(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      code: code ?? this.code,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CatalogEntry &&
      other.id == id &&
      other.kind == kind &&
      other.name == name &&
      other.code == code &&
      other.description == description &&
      other.isActive == isActive;

  @override
  int get hashCode =>
      Object.hash(id, kind, name, code, description, isActive);
}

/// Etiquetas cortas de los días, en el orden de `DateTime.weekday`
/// (1 = lunes ... 7 = domingo).
const List<String> weekdayLabels = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

/// Formatea minutos desde la medianoche como `HH:mm` de 24 horas.
String formatMinutes(int minutes) {
  final hours = (minutes ~/ 60).toString().padLeft(2, '0');
  final mins = (minutes % 60).toString().padLeft(2, '0');
  return '$hours:$mins';
}

/// Turno configurable.
///
/// `startMinutes`/`endMinutes` son minutos desde la medianoche y `weekdays`
/// usa la convención de `DateTime` (1 = lunes ... 7 = domingo). Los horarios
/// no se fijan en el código: el profesor los define.
@immutable
class TeachingShiftEntry {
  const TeachingShiftEntry({
    required this.id,
    required this.name,
    required this.startMinutes,
    required this.endMinutes,
    required this.weekdays,
    this.isActive = true,
  });

  final String id;
  final String name;
  final int startMinutes;
  final int endMinutes;
  final Set<int> weekdays;
  final bool isActive;

  String get scheduleLabel =>
      '${formatMinutes(startMinutes)} – ${formatMinutes(endMinutes)}';

  String get weekdaysLabel {
    final days = weekdays.toList()..sort();
    return days.map((day) => weekdayLabels[day - 1]).join(' ');
  }

  TeachingShiftEntry copyWith({
    String? id,
    String? name,
    int? startMinutes,
    int? endMinutes,
    Set<int>? weekdays,
    bool? isActive,
  }) {
    return TeachingShiftEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      weekdays: weekdays ?? this.weekdays,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TeachingShiftEntry &&
      other.id == id &&
      other.name == name &&
      other.startMinutes == startMinutes &&
      other.endMinutes == endMinutes &&
      setEquals(other.weekdays, weekdays) &&
      other.isActive == isActive;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        startMinutes,
        endMinutes,
        Object.hashAllUnordered(weekdays),
        isActive,
      );
}
