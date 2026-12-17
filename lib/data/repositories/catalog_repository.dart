import 'dart:async';

import '../../core/database/app_database.dart';
import '../models/catalog_models.dart';
import '../models/date_time_codec.dart';

abstract interface class SubjectRepository {
  Stream<List<Subject>> watchAll({bool includeInactive = false});
  Future<Subject?> getById(String id);
  Future<void> save(Subject subject);
  Future<void> setActive(String id, bool isActive);
}

abstract interface class GroupRepository {
  Stream<List<StudentGroup>> watchAll({bool includeInactive = false});
  Future<StudentGroup?> getById(String id);
  Future<void> save(StudentGroup group);
  Future<void> setActive(String id, bool isActive);
}

abstract interface class ActivityTypeRepository {
  Stream<List<ActivityType>> watchAll({bool includeInactive = false});
  Future<ActivityType?> getById(String id);
  Future<void> save(ActivityType type);
  Future<void> setActive(String id, bool isActive);
}

abstract interface class TeachingShiftRepository {
  Stream<List<TeachingShift>> watchAll({bool includeInactive = false});
  Future<void> save(TeachingShift shift);
  Future<void> setActive(String id, bool isActive);
}

abstract class _CatalogRepositoryBase {
  _CatalogRepositoryBase(this.database);
  final AppDatabase database;
  final _changes = StreamController<void>.broadcast();

  String get now => DateTimeCodec.toUtcIso(DateTime.now());

  Stream<List<T>> watch<T>(Future<List<T>> Function() load) async* {
    yield await load();
    yield* _changes.stream.asyncMap((_) => load());
  }

  void notifyChanged() => _changes.add(null);
  Future<void> dispose() => _changes.close();

  void requireId(String id) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Debe ser un identificador estable.');
    }
  }
}

class LocalSubjectRepository extends _CatalogRepositoryBase
    implements SubjectRepository {
  LocalSubjectRepository(super.database);

  Future<List<Subject>> _load(bool includeInactive) async {
    final rows = await database.connection.runSelect(
      'SELECT id,name,code,is_active FROM subjects'
      '${includeInactive ? '' : ' WHERE is_active=1'} ORDER BY name COLLATE NOCASE',
      const [],
    );
    return rows
        .map((r) => Subject(
              id: r['id']! as String,
              name: r['name']! as String,
              code: r['code'] as String?,
              isActive: (r['is_active']! as int) == 1,
            ))
        .toList(growable: false);
  }

  @override
  Stream<List<Subject>> watchAll({bool includeInactive = false}) =>
      watch(() => _load(includeInactive));

  @override
  Future<Subject?> getById(String id) async {
    final rows = await database.connection.runSelect(
      'SELECT id,name,code,is_active FROM subjects WHERE id=?',
      [id],
    );
    if (rows.isEmpty) return null;
    final r = rows.single;
    return Subject(
        id: r['id']! as String,
        name: r['name']! as String,
        code: r['code'] as String?,
        isActive: (r['is_active']! as int) == 1);
  }

  @override
  Future<void> save(Subject subject) async {
    requireId(subject.id);
    if (subject.name.trim().isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }
    await database.connection.runInsert(
      'INSERT INTO subjects(id,name,code,is_active,created_at,updated_at) '
      'VALUES(?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET name=excluded.name,'
      'code=excluded.code,is_active=excluded.is_active,updated_at=excluded.updated_at',
      [
        subject.id,
        subject.name.trim(),
        subject.code,
        subject.isActive ? 1 : 0,
        now,
        now
      ],
    );
    notifyChanged();
  }

  @override
  Future<void> setActive(String id, bool isActive) async {
    requireId(id);
    final count = await database.connection.runUpdate(
      'UPDATE subjects SET is_active=?,updated_at=? WHERE id=?',
      [isActive ? 1 : 0, now, id],
    );
    if (count == 0) throw StateError('No existe la asignatura $id.');
    notifyChanged();
  }
}

class LocalGroupRepository extends _CatalogRepositoryBase
    implements GroupRepository {
  LocalGroupRepository(super.database);

  Future<List<StudentGroup>> _load(bool includeInactive) async {
    final rows = await database.connection.runSelect(
      'SELECT id,name,description,is_active FROM student_groups'
      '${includeInactive ? '' : ' WHERE is_active=1'} ORDER BY name COLLATE NOCASE',
      const [],
    );
    return rows
        .map((r) => StudentGroup(
              id: r['id']! as String,
              name: r['name']! as String,
              description: r['description'] as String?,
              isActive: (r['is_active']! as int) == 1,
            ))
        .toList(growable: false);
  }

  @override
  Stream<List<StudentGroup>> watchAll({bool includeInactive = false}) =>
      watch(() => _load(includeInactive));

  @override
  Future<StudentGroup?> getById(String id) async {
    final rows = await database.connection.runSelect(
      'SELECT id,name,description,is_active FROM student_groups WHERE id=?',
      [id],
    );
    if (rows.isEmpty) return null;
    final r = rows.single;
    return StudentGroup(
        id: r['id']! as String,
        name: r['name']! as String,
        description: r['description'] as String?,
        isActive: (r['is_active']! as int) == 1);
  }

  @override
  Future<void> save(StudentGroup group) async {
    requireId(group.id);
    if (group.name.trim().isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }
    await database.connection.runInsert(
      'INSERT INTO student_groups(id,name,description,is_active,created_at,updated_at) '
      'VALUES(?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET name=excluded.name,'
      'description=excluded.description,is_active=excluded.is_active,updated_at=excluded.updated_at',
      [
        group.id,
        group.name.trim(),
        group.description,
        group.isActive ? 1 : 0,
        now,
        now
      ],
    );
    notifyChanged();
  }

  @override
  Future<void> setActive(String id, bool isActive) async {
    requireId(id);
    final count = await database.connection.runUpdate(
      'UPDATE student_groups SET is_active=?,updated_at=? WHERE id=?',
      [isActive ? 1 : 0, now, id],
    );
    if (count == 0) throw StateError('No existe el grupo $id.');
    notifyChanged();
  }
}

class LocalActivityTypeRepository extends _CatalogRepositoryBase
    implements ActivityTypeRepository {
  LocalActivityTypeRepository(super.database);

  Future<List<ActivityType>> _load(bool includeInactive) async {
    final rows = await database.connection.runSelect(
      'SELECT id,name,description,is_active FROM activity_types'
      '${includeInactive ? '' : ' WHERE is_active=1'} ORDER BY name COLLATE NOCASE',
      const [],
    );
    return rows
        .map((r) => ActivityType(
              id: r['id']! as String,
              name: r['name']! as String,
              description: r['description'] as String?,
              isActive: (r['is_active']! as int) == 1,
            ))
        .toList(growable: false);
  }

  @override
  Stream<List<ActivityType>> watchAll({bool includeInactive = false}) =>
      watch(() => _load(includeInactive));

  @override
  Future<ActivityType?> getById(String id) async {
    final rows = await database.connection.runSelect(
      'SELECT id,name,description,is_active FROM activity_types WHERE id=?',
      [id],
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return ActivityType(
      id: row['id']! as String,
      name: row['name']! as String,
      description: row['description'] as String?,
      isActive: (row['is_active']! as int) == 1,
    );
  }

  @override
  Future<void> save(ActivityType type) async {
    requireId(type.id);
    if (type.name.trim().isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }
    await database.connection.runInsert(
      'INSERT INTO activity_types(id,name,description,is_active,created_at,updated_at) '
      'VALUES(?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET name=excluded.name,'
      'description=excluded.description,is_active=excluded.is_active,updated_at=excluded.updated_at',
      [
        type.id,
        type.name.trim(),
        type.description,
        type.isActive ? 1 : 0,
        now,
        now
      ],
    );
    notifyChanged();
  }

  @override
  Future<void> setActive(String id, bool isActive) async {
    requireId(id);
    final count = await database.connection.runUpdate(
      'UPDATE activity_types SET is_active=?,updated_at=? WHERE id=?',
      [isActive ? 1 : 0, now, id],
    );
    if (count == 0) throw StateError('No existe el tipo de actividad $id.');
    notifyChanged();
  }
}

class LocalTeachingShiftRepository extends _CatalogRepositoryBase
    implements TeachingShiftRepository {
  LocalTeachingShiftRepository(super.database);

  Future<List<TeachingShift>> _load(bool includeInactive) async {
    final rows = await database.connection.runSelect(
      'SELECT id,name,start_minutes,end_minutes,weekdays_mask,is_active '
      'FROM teaching_shifts'
      '${includeInactive ? '' : ' WHERE is_active=1'} ORDER BY start_minutes',
      const [],
    );
    return rows.map((r) {
      final mask = r['weekdays_mask']! as int;
      return TeachingShift(
        id: r['id']! as String,
        name: r['name']! as String,
        startMinutes: r['start_minutes']! as int,
        endMinutes: r['end_minutes']! as int,
        weekdays: {
          for (var day = 1; day <= 7; day++)
            if ((mask & (1 << (day - 1))) != 0) day
        },
        isActive: (r['is_active']! as int) == 1,
      );
    }).toList(growable: false);
  }

  @override
  Stream<List<TeachingShift>> watchAll({bool includeInactive = false}) =>
      watch(() => _load(includeInactive));

  @override
  Future<void> save(TeachingShift shift) async {
    requireId(shift.id);
    if (shift.name.trim().isEmpty ||
        shift.startMinutes < 0 ||
        shift.startMinutes > 1439 ||
        shift.endMinutes < 1 ||
        shift.endMinutes > 1440 ||
        shift.endMinutes <= shift.startMinutes ||
        shift.weekdays.isEmpty ||
        shift.weekdays.any((d) => d < 1 || d > 7)) {
      throw ArgumentError('Los datos del turno no son válidos.');
    }
    final mask =
        shift.weekdays.fold<int>(0, (value, day) => value | (1 << (day - 1)));
    await database.connection.runInsert(
      'INSERT INTO teaching_shifts(id,name,start_minutes,end_minutes,weekdays_mask,'
      'is_active,created_at,updated_at) VALUES(?,?,?,?,?,?,?,?) '
      'ON CONFLICT(id) DO UPDATE SET name=excluded.name,start_minutes=excluded.start_minutes,'
      'end_minutes=excluded.end_minutes,weekdays_mask=excluded.weekdays_mask,'
      'is_active=excluded.is_active,updated_at=excluded.updated_at',
      [
        shift.id,
        shift.name.trim(),
        shift.startMinutes,
        shift.endMinutes,
        mask,
        shift.isActive ? 1 : 0,
        now,
        now
      ],
    );
    notifyChanged();
  }

  @override
  Future<void> setActive(String id, bool isActive) async {
    requireId(id);
    final count = await database.connection.runUpdate(
      'UPDATE teaching_shifts SET is_active=?,updated_at=? WHERE id=?',
      [isActive ? 1 : 0, now, id],
    );
    if (count == 0) throw StateError('No existe el turno $id.');
    notifyChanged();
  }
}
