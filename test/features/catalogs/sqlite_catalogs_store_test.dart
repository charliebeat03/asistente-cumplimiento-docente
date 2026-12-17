import 'package:docentrack/core/database/app_database.dart';
import 'package:docentrack/data/repositories/catalog_repository.dart';
import 'package:docentrack/features/catalogs/data/sqlite_catalogs_store.dart';
import 'package:docentrack/features/catalogs/models/catalog_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adapts catalog entries and shifts to SQLite repositories', () async {
    final database = await AppDatabase.inMemory();
    final subjects = LocalSubjectRepository(database);
    final groups = LocalGroupRepository(database);
    final types = LocalActivityTypeRepository(database);
    final shifts = LocalTeachingShiftRepository(database);
    final store = SqliteCatalogsStore(
      subjects: subjects,
      groups: groups,
      activityTypes: types,
      shifts: shifts,
    );

    const subject = CatalogEntry(
      id: 'subject-adapter',
      kind: CatalogKind.subject,
      name: 'Matemática',
      code: 'MAT',
    );
    await store.saveEntry(subject);
    expect((await subjects.getById(subject.id))?.name, 'Matemática');
    expect(
      (await store.watchEntries(CatalogKind.subject).first).single,
      subject,
    );

    await store.setEntryActive(subject.id, false);
    expect(await store.watchEntries(CatalogKind.subject).first, isEmpty);

    const shift = TeachingShiftEntry(
      id: 'shift-adapter',
      name: 'Matutino',
      startMinutes: 420,
      endMinutes: 720,
      weekdays: {1, 2, 3, 4, 5},
    );
    await store.saveShift(shift);
    expect((await store.watchShifts().first).single, shift);

    await store.dispose();
    await subjects.dispose();
    await groups.dispose();
    await types.dispose();
    await shifts.dispose();
    await database.close();
  });
}
