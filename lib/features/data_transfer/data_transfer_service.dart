import 'dart:convert';

import '../../core/database/app_database.dart';

/// Copias JSON portables de todos los datos locales de DocenTrack.
class DataTransferService {
  DataTransferService(this.database);

  final AppDatabase database;

  static const _tables = <String, List<String>>{
    'subjects': [
      'id', 'name', 'code', 'is_active', 'created_at', 'updated_at',
    ],
    'student_groups': [
      'id', 'name', 'description', 'is_active', 'created_at', 'updated_at',
    ],
    'activity_types': [
      'id', 'name', 'description', 'is_active', 'created_at', 'updated_at',
    ],
    'teaching_shifts': [
      'id', 'name', 'start_minutes', 'end_minutes', 'weekdays_mask',
      'is_active', 'created_at', 'updated_at',
    ],
    'teaching_activities': [
      'id', 'planned_start', 'planned_end', 'subject_id', 'group_id',
      'activity_type_id', 'shift_id', 'description', 'status', 'created_at',
      'updated_at',
    ],
    'activity_evidences': [
      'id', 'activity_id', 'confirmed_at', 'latitude', 'longitude',
      'accuracy_meters', 'location_captured_at', 'photo_path', 'notes',
      'confirmation_type', 'created_at',
    ],
    'activity_status_events': [
      'id', 'activity_id', 'previous_status', 'new_status', 'occurred_at',
      'reason', 'source',
    ],
  };

  Future<String> exportJson() async {
    final data = <String, Object?>{};
    for (final table in _tables.keys) {
      data[table] = await database.connection.runSelect(
        'SELECT * FROM $table',
        const [],
      );
    }
    return const JsonEncoder.withIndent('  ').convert({
      'format': 'docentrack-backup',
      'schemaVersion': AppDatabase.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'data': data,
    });
  }

  /// Restaura como combinación segura: no sobrescribe filas con el mismo ID.
  /// Las tablas se insertan en orden de dependencias para respetar claves foráneas.
  Future<int> importJson(String source) async {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'docentrack-backup' ||
        decoded['schemaVersion'] != AppDatabase.schemaVersion ||
        decoded['data'] is! Map<String, dynamic>) {
      throw const FormatException(
        'El archivo no es una copia compatible de DocenTrack.',
      );
    }
    final data = decoded['data'] as Map<String, dynamic>;
    var importedRows = 0;
    await database.transaction(() async {
      for (final entry in _tables.entries) {
        final rawRows = data[entry.key];
        if (rawRows == null) continue;
        if (rawRows is! List) {
          throw FormatException('La tabla ${entry.key} tiene un formato inválido.');
        }
        for (final raw in rawRows) {
          if (raw is! Map<String, dynamic>) {
            throw FormatException('Hay un registro inválido en ${entry.key}.');
          }
          final columns = raw.keys.toList(growable: false);
          if (columns.isEmpty ||
              columns.any((column) => !entry.value.contains(column))) {
            throw FormatException('La tabla ${entry.key} contiene campos no permitidos.');
          }
          final required = entry.value.where((column) =>
              column == 'id' ||
              column == 'name' ||
              column == 'created_at' ||
              column == 'updated_at' ||
              column == 'planned_start' ||
              column == 'subject_id' ||
              column == 'group_id' ||
              column == 'activity_type_id' ||
              column == 'status' ||
              column == 'activity_id' ||
              column == 'confirmed_at' ||
              column == 'latitude' ||
              column == 'longitude' ||
              column == 'location_captured_at' ||
              column == 'confirmation_type' ||
              column == 'new_status' ||
              column == 'occurred_at' ||
              column == 'source');
          if (required.any((column) => !raw.containsKey(column))) {
            throw FormatException('Faltan campos obligatorios en ${entry.key}.');
          }
          final placeholders = List.filled(columns.length, '?').join(',');
          final names = columns.join(',');
          await database.connection.runInsert(
            'INSERT OR IGNORE INTO ${entry.key} ($names) VALUES ($placeholders)',
            [for (final column in columns) raw[column]],
          );
          importedRows++;
        }
      }
    });
    return importedRows;
  }
}
