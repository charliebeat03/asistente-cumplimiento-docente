import 'dart:io';

import 'package:docentrack/core/database/app_database.dart';
import 'package:docentrack/data/models/catalog_models.dart';
import 'package:docentrack/data/repositories/catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('initializes the complete schema and enables foreign keys', () async {
    final database = await AppDatabase.inMemory();
    addTearDown(database.close);

    final version = await database.connection.runSelect(
      'PRAGMA user_version',
      const [],
    );
    expect(version.single['user_version'], 1);

    final tables = await database.connection.runSelect(
      "SELECT name FROM sqlite_master WHERE type='table'",
      const [],
    );
    final names = tables.map((row) => row['name']).toSet();
    expect(
        names,
        containsAll({
          'subjects',
          'student_groups',
          'activity_types',
          'teaching_shifts',
          'teaching_activities',
          'activity_evidences',
          'activity_status_events',
        }));

    final foreignKeys = await database.connection.runSelect(
      'PRAGMA foreign_keys',
      const [],
    );
    expect(foreignKeys.single['foreign_keys'], 1);
  });


  test('keeps catalog data after closing and reopening the database', () async {
    final directory = await Directory.systemTemp.createTemp('docentrack-db-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/docentrack.sqlite');

    final firstDatabase = await AppDatabase.openAt(file);
    final firstRepository = LocalSubjectRepository(firstDatabase);
    await firstRepository.save(
      const Subject(id: 'persisted-subject', name: 'Física'),
    );
    await firstRepository.dispose();
    await firstDatabase.close();

    final reopenedDatabase = await AppDatabase.openAt(file);
    addTearDown(reopenedDatabase.close);
    final reopenedRepository = LocalSubjectRepository(reopenedDatabase);
    addTearDown(reopenedRepository.dispose);

    expect(
      (await reopenedRepository.getById('persisted-subject'))?.name,
      'Física',
    );
  });

  test('rejects activities with missing catalog references', () async {
    final database = await AppDatabase.inMemory();
    addTearDown(database.close);

    await expectLater(
      database.connection.runInsert(
        'INSERT INTO teaching_activities(id,planned_start,subject_id,group_id,'
        'activity_type_id,status,created_at,updated_at) VALUES(?,?,?,?,?,?,?,?)',
        [
          'activity-1',
          DateTime.utc(2026, 12, 16).toIso8601String(),
          'missing-subject',
          'missing-group',
          'missing-type',
          'scheduled',
          DateTime.now().toUtc().toIso8601String(),
          DateTime.now().toUtc().toIso8601String(),
        ],
      ),
      throwsA(anything),
    );
  });
}
