import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/database/app_database.dart';

/// Copias JSON portables de todos los datos locales de DocenTrack.
class DataTransferService {
  DataTransferService(this.database);

  final AppDatabase database;

  static const _tables = <String, List<String>>{
    'subjects': [
      'id',
      'name',
      'code',
      'is_active',
      'created_at',
      'updated_at',
    ],
    'student_groups': [
      'id',
      'name',
      'description',
      'is_active',
      'created_at',
      'updated_at',
    ],
    'activity_types': [
      'id',
      'name',
      'description',
      'is_active',
      'created_at',
      'updated_at',
    ],
    'teaching_shifts': [
      'id',
      'name',
      'start_minutes',
      'end_minutes',
      'weekdays_mask',
      'is_active',
      'created_at',
      'updated_at',
    ],
    'teaching_activities': [
      'id',
      'planned_start',
      'planned_end',
      'subject_id',
      'group_id',
      'activity_type_id',
      'shift_id',
      'description',
      'status',
      'created_at',
      'updated_at',
    ],
    'activity_evidences': [
      'id',
      'activity_id',
      'confirmed_at',
      'latitude',
      'longitude',
      'accuracy_meters',
      'location_captured_at',
      'photo_path',
      'notes',
      'confirmation_type',
      'created_at',
    ],
    'activity_status_events': [
      'id',
      'activity_id',
      'previous_status',
      'new_status',
      'occurred_at',
      'reason',
      'source',
    ],
  };

  Future<String> exportJson() async {
    final data = <String, Object?>{};
    for (final table in _tables.keys) {
      final rows = await database.connection.runSelect(
        'SELECT * FROM $table',
        const [],
      );
      if (table == 'activity_evidences') {
        final withPhotos = <Map<String, Object?>>[];
        for (final source in rows) {
          final row = Map<String, Object?>.from(source);
          final photoPath = row['photo_path'] as String?;
          if (photoPath != null && await File(photoPath).exists()) {
            row['photoBase64'] =
                base64Encode(await File(photoPath).readAsBytes());
            row['photoExtension'] = p.extension(photoPath);
          }
          withPhotos.add(row);
        }
        data[table] = withPhotos;
      } else {
        data[table] = rows;
      }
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
    Directory? evidenceDirectory;
    await database.transaction(() async {
      for (final entry in _tables.entries) {
        final rawRows = data[entry.key];
        if (rawRows == null) continue;
        if (rawRows is! List) {
          throw FormatException(
              'La tabla ${entry.key} tiene un formato inválido.');
        }
        for (final raw in rawRows) {
          if (raw is! Map<String, dynamic>) {
            throw FormatException('Hay un registro inválido en ${entry.key}.');
          }
          final row = Map<String, dynamic>.from(raw);
          String? restoredPhotoPath;
          if (entry.key == 'activity_evidences' &&
              row['photoBase64'] is String) {
            final bytes = base64Decode(row.remove('photoBase64') as String);
            final requestedExtension =
                (row.remove('photoExtension') as String?)?.toLowerCase();
            final extension = const ['.jpg', '.jpeg', '.png', '.webp']
                    .contains(requestedExtension)
                ? requestedExtension!
                : '.jpg';
            evidenceDirectory ??= Directory(
              p.join(
                  (await getApplicationDocumentsDirectory()).path, 'evidence'),
            );
            await evidenceDirectory!.create(recursive: true);
            final photoPath = p.join(
              evidenceDirectory!.path,
              'restored_${DateTime.now().microsecondsSinceEpoch}_$importedRows$extension',
            );
            await File(photoPath).writeAsBytes(bytes, flush: true);
            row['photo_path'] = photoPath;
            restoredPhotoPath = photoPath;
          }
          final columns = row.keys.toList(growable: false);
          if (columns.isEmpty ||
              columns.any((column) => !entry.value.contains(column))) {
            throw FormatException(
                'La tabla ${entry.key} contiene campos no permitidos.');
          }
          final required = switch (entry.key) {
            'subjects' => [
                'id',
                'name',
                'is_active',
                'created_at',
                'updated_at'
              ],
            'student_groups' => [
                'id',
                'name',
                'is_active',
                'created_at',
                'updated_at'
              ],
            'activity_types' => [
                'id',
                'name',
                'is_active',
                'created_at',
                'updated_at'
              ],
            'teaching_shifts' => [
                'id',
                'name',
                'start_minutes',
                'end_minutes',
                'weekdays_mask',
                'is_active',
                'created_at',
                'updated_at',
              ],
            'teaching_activities' => [
                'id',
                'planned_start',
                'subject_id',
                'group_id',
                'activity_type_id',
                'status',
                'created_at',
                'updated_at',
              ],
            'activity_evidences' => [
                'id',
                'activity_id',
                'confirmed_at',
                'latitude',
                'longitude',
                'location_captured_at',
                'confirmation_type',
                'created_at',
              ],
            'activity_status_events' => [
                'id',
                'activity_id',
                'new_status',
                'occurred_at',
                'source',
              ],
            _ => const <String>[],
          };
          if (required.any((column) => !row.containsKey(column))) {
            throw FormatException(
                'Faltan campos obligatorios en ${entry.key}.');
          }
          final placeholders = List.filled(columns.length, '?').join(',');
          final names = columns.join(',');
          // `runInsert` devuelve el último rowid, no las filas afectadas; para
          // saber si `INSERT OR IGNORE` insertó de verdad se usa `runUpdate`,
          // que devuelve `changes()` (0 cuando la fila ya existía).
          final inserted = await database.connection.runUpdate(
            'INSERT OR IGNORE INTO ${entry.key} ($names) VALUES ($placeholders)',
            [for (final column in columns) row[column]],
          );
          if (inserted == 0) {
            // El registro ya existía: no se cuenta como importado y no se
            // deja una fotografía restaurada huérfana en el almacenamiento.
            await _deleteQuietly(restoredPhotoPath);
            continue;
          }
          importedRows++;
        }
      }
    });
    return importedRows;
  }

  Future<void> _deleteQuietly(String? path) async {
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      return;
    }
  }
}
