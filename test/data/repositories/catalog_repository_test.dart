import 'package:docentrack/core/database/app_database.dart';
import 'package:docentrack/data/models/catalog_models.dart';
import 'package:docentrack/data/repositories/catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = await AppDatabase.inMemory();
  });

  tearDown(() => database.close());

  test('creates, updates and deactivates subjects without deleting them',
      () async {
    final repository = LocalSubjectRepository(database);
    addTearDown(repository.dispose);

    const subject = Subject(id: 'subject-1', name: 'Matemática', code: 'MAT');
    await repository.save(subject);
    await repository.save(const Subject(
      id: 'subject-1',
      name: 'Matemática avanzada',
      code: 'MAT-2',
    ));

    expect(
        (await repository.getById('subject-1'))?.name, 'Matemática avanzada');
    await repository.setActive('subject-1', false);
    expect(await repository.getById('subject-1'), isNotNull);
    expect(
      await repository.watchAll().first,
      isEmpty,
    );
    expect(
      (await repository.watchAll(includeInactive: true).first).single.isActive,
      isFalse,
    );
  });

  test('persists groups and activity types', () async {
    final groups = LocalGroupRepository(database);
    final types = LocalActivityTypeRepository(database);
    addTearDown(groups.dispose);
    addTearDown(types.dispose);

    await groups.save(const StudentGroup(
      id: 'group-1',
      name: '10mo A',
      description: 'Sección A',
    ));
    await types.save(const ActivityType(
      id: 'type-1',
      name: 'Práctica',
      description: 'Laboratorio',
    ));

    expect((await groups.getById('group-1'))?.description, 'Sección A');
    expect((await types.watchAll().first).single.name, 'Práctica');
  });

  test('round-trips shift weekdays using a bit mask', () async {
    final repository = LocalTeachingShiftRepository(database);
    addTearDown(repository.dispose);

    const shift = TeachingShift(
      id: 'shift-1',
      name: 'Matutino',
      startMinutes: 7 * 60,
      endMinutes: 12 * 60,
      weekdays: {1, 3, 5},
    );
    await repository.save(shift);

    final stored = (await repository.watchAll().first).single;
    expect(stored.startMinutes, 420);
    expect(stored.endMinutes, 720);
    expect(stored.weekdays, {1, 3, 5});
  });

  test('rejects invalid shifts', () async {
    final repository = LocalTeachingShiftRepository(database);
    addTearDown(repository.dispose);

    await expectLater(
      repository.save(const TeachingShift(
        id: 'bad-shift',
        name: 'Inválido',
        startMinutes: 10 * 60,
        endMinutes: 9 * 60,
        weekdays: {1},
      )),
      throwsArgumentError,
    );
  });
}
