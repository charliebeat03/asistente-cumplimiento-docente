import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/database/app_database.dart';
import '../../../lib/features/data_transfer/data_transfer_service.dart';

void main() {
  group('DataTransferService', () {
    late AppDatabase source;

    setUp(() async {
      source = await AppDatabase.inMemory();
    });

    tearDown(() async {
      await source.close();
    });

    test('exports and restores catalog records offline', () async {
      await source.connection.runInsert(
        'INSERT INTO subjects(id,name,code,is_active,created_at,updated_at) '
        'VALUES(?,?,?,?,?,?)',
        [
          'subject-1',
          'Matemática',
          'MAT',
          1,
          '2026-12-17T10:00:00.000Z',
          '2026-12-17T10:00:00.000Z',
        ],
      );

      final backup = await DataTransferService(source).exportJson();
      final destination = await AppDatabase.inMemory();
      addTearDown(destination.close);

      final processed =
          await DataTransferService(destination).importJson(backup);
      final rows = await destination.connection.runSelect(
        'SELECT id,name,code FROM subjects WHERE id=?',
        ['subject-1'],
      );

      expect(processed, 1);
      expect(rows.single['name'], 'Matemática');
      expect(rows.single['code'], 'MAT');
    });

    test('rejects unsupported backup formats', () async {
      expect(
        () => DataTransferService(source).importJson('{"format":"unknown"}'),
        throwsFormatException,
      );
    });

    test('does not count rows already present as imported', () async {
      await source.connection.runInsert(
        'INSERT INTO subjects(id,name,code,is_active,created_at,updated_at) '
        'VALUES(?,?,?,?,?,?)',
        [
          'subject-dup',
          'Química',
          'QUI',
          1,
          '2026-12-17T10:00:00.000000Z',
          '2026-12-17T10:00:00.000000Z',
        ],
      );
      final backup = await DataTransferService(source).exportJson();
      final destination = await AppDatabase.inMemory();
      addTearDown(destination.close);
      final service = DataTransferService(destination);

      expect(await service.importJson(backup), 1);
      expect(await service.importJson(backup), 0);
      final rows = await destination.connection.runSelect(
        'SELECT id FROM subjects WHERE id=?',
        ['subject-dup'],
      );
      expect(rows, hasLength(1));
    });

    test('rejects columns outside the schema allowlist', () async {
      const invalid = '''
      {
        "format": "docentrack-backup",
        "schemaVersion": 1,
        "data": {
          "subjects": [{
            "id": "s1",
            "name": "Prueba",
            "is_active": 1,
            "created_at": "2026-12-17T10:00:00.000Z",
            "updated_at": "2026-12-17T10:00:00.000Z",
            "danger": "not allowed"
          }]
        }
      }
      ''';

      expect(
        () => DataTransferService(source).importJson(invalid),
        throwsFormatException,
      );
    });
  });
}
