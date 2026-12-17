import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../models/catalog_models.dart';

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
  Future<void> save(ActivityType type);
  Future<void> setActive(String id, bool isActive);
}

abstract interface class TeachingShiftRepository {
  Stream<List<TeachingShift>> watchAll({bool includeInactive = false});
  Future<void> save(TeachingShift shift);
  Future<void> setActive(String id, bool isActive);
}

/// Implementación SQLite/Drift de los cuatro catálogos.
/// Las emisiones se invalidan después de cada escritura realizada por esta
/// instancia; cada suscriptor recibe primero una lectura consistente.
class LocalCatalogRepository
    implements SubjectRepository, GroupRepository, ActivityTypeRepository,
        TeachingShiftRepository {
  LocalCatalogRepository(this._database);

  final AppDatabase _database;
  final _uuid = const Uuid();
  final _changes = StreamController<void>.broadcast();

  String _now() => DateTime.now().toUtc().toIso8601String();
  String _date(DateTime value) => value.toUtc().toIso8601String();

  @override
  Stream<List<Subject>> watchAll({bool includeInactive = false}) async* {
    yield await _subjects(includeInactive);
    yield* _changes.stream.asyncMap((_) => _subjects(includeInactive));
  }

  Future<List<Subject>> _subjects(bool includeInactive) async {
    final rows = await _database.connection.runSelect(
      'SELECT id, name, code, is_active FROM subjects'
      '${includeInactive ? '' : ' WHERE is_active = 1'} ORDER BY name COLLATE NOCASE',
      const [],
    );
    return rows.map((r) => Subject(
      id: r['id']! as String,
      name: r['name']! as String,
      code: r['code'] as String?,
      isActive: (r['is_active']! as int) == 1,
    )).toList(growable: false);
  }

  @override
  Future<Subject?> getById(String id) async {
    final rows = await _database.connection.runSelect(
      'SELECT id, name, code, is_active FROM subjects WHERE id = ?',
      [id],
    );
    if (rows.isEmpty) return null;
    final r = rows.single;
    return Subject(id: r['id']! as String, name: r['name']! as String,
      code: r['code'] as String?, isActive: (r['is_active']! as int) == 1);
  }

  @override
  Future<void> save(Subject subject) async {
    final now = _now();
    await _database.connection.runInsert(
      'INSERT INTO subjects(id,name,code,is_active,created_at,updated_at) '
      'VALUES(?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET '
      'name=excluded.name, code=excluded.code, is_active=excluded.is_active, '
      'updated_at=excluded.updated_at',
      [subject.id.isEmpty ? _uuid.v4() : subject.id, subject.name.trim(),
        subject.code, subject.isActive ? 1 : 0, now, now],
    );
    _changes.add(null);
  }

  @override
  Future<void> setActive(String id, bool isActive) async {
    final count = await _database.connection.runUpdate(
      'UPDATE subjects SET is_active = ?, updated_at = ? WHERE id = ?',
      [isActive ? 1 : 0, _now(), id],
    );
    if (count == 0) throw StateError('No existe la asignatura $id.');
    _changes.add(null);
  }

  @override
  Stream<List<StudentGroup>> watchAll({bool includeInactive = false}) async* {
    yield await _groups(includeInactive);
    yield* _changes.stream.asyncMap((_) => _groups(includeInactive));
  }

  Future<List<StudentGroup>> _groups(bool includeInactive) async {
    final rows = await _database.connection.runSelect(
      'SELECT id,name,description,is_active FROM student_groups'
      '${includeInactive ? '' : ' WHERE is_active = 1'} ORDER BY name COLLATE NOCASE',
      const [],
    );
    return rows.map((r) => StudentGroup(id: r['id']! as String,
      name: r['name']! as String, description: r['description'] as String?,
      isActive: (r['is_active']! as int) == 1)).toList(growable: false);
  }

  @override
  Future<StudentGroup?> getById(String id) async {
    final rows = await _database.connection.runSelect(
      'SELECT id,name,description,is_active FROM student_groups WHERE id = ?',
      [id],
    );
    if (rows.isEmpty) return null;
    final r = rows.single;
    return StudentGroup(id: r['id']! as String, name: r['name']! as String,
      description: r['description'] as String?,
      isActive: (r['is_active']! as int) == 1);
  }

  @override
  Future<void> save(StudentGroup group) async {
    final now = _now();
    await _database.connection.runInsert(
      'INSERT INTO student_groups(id,name,description,is_active,created_at,updated_at) '
      'VALUES(?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET '
      'name=excluded.name,description=excluded.description,'
      'is_active=excluded.is_active,updated_at=excluded.updated_at',
      [group.id.isEmpty ? _uuid.v4() : group.id, group.name.trim(),
        group.description, group.isActive ? 1 : 0, now, now],
    );
    _changes.add(null);
  }

  @override
  Future<void> setActive(String id, bool isActive) async {
    final count = await _database.connection.runUpdate(
      'UPDATE student_groups SET is_active=?,updated_at=? WHERE id=?',
      [isActive ? 1 : 0, _now(), id],
    );
    if (count == 0) throw StateError('No existe el grupo $id.');
    _changes.add(null);
  }

  @override
  Stream<List<ActivityType>> watchAll({bool includeInactive = false}) async* {
    yield await _types(includeInactive);
    yield* _changes.stream.asyncMap((_) => _types(includeInactive));
  }

  Future<List<ActivityType>> _types(bool includeInactive) async {
    final rows = await _database.connection.runSelect(
      'SELECT id,name,description,is_active FROM activity_types'
      '${includeInactive ? '' : ' WHERE is_active = 1'} ORDER BY name COLLATE NOCASE',
      const [],
    );
    return rows.map((r) => ActivityType(id: r['id']! as String,
      name: r['name']! as String, description: r['description'] as String?,
      isActive: (r['is_active']! as int) == 1)).toList(growable: false);
  }

  @override
  Future<void> save(ActivityType type) async {
    final now = _now();
    await _database.connection.runInsert(
      'INSERT INTO activity_types(id,name,description,is_active,created_at,updated_at) '
      'VALUES(?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET '
      'name=excluded.name,description=excluded.description,'
      'is_active=excluded.is_active,updated_at=excluded.updated_at',
      [type.id.isEmpty ? _uuid.v4() : type.id, type.name.trim(),
        type.description, type.isActive ? 1 : 0, now, now],
    );
    _changes.add(null);
  }

  @override
  Future<void> setActive(String id, bool isActive) async {
    final count = await _database.connection.runUpdate(
      'UPDATE activity_types SET is_active=?,updated_at=? WHERE id=?',
      [isActive ? 1 : 0, _now(), id],
    );
    if (count == 0) throw StateError('No existe el tipo de actividad $id.');
    _changes.add(null);
  }

  @override
  Stream<List<TeachingShift>> watchAll({bool includeInactive = false}) async* {
    yield await _shifts(includeInactive);
    yield* _changes.stream.asyncMap((_) => _shifts(includeInactive));
  }

  Future<List<TeachingShift>> _shifts(bool includeInactive) async {
    final rows = await _database.connection.runSelect(
      'SELECT id,name,start_minutes,end_minutes,weekdays_mask,is_active '
      'FROM teaching_shifts'
      '${includeInactive ? '' : ' WHERE is_active = 1'} ORDER BY start_minutes',
      const [],
    );
    return rows.map(_shiftFromRow).toList(growable: false);
  }

  TeachingShift _shiftFromRow(Map<String, Object?> r) {
    final mask = r['weekdays_mask']! as int;
    return TeachingShift(
      id: r['id']! as String,
      name: r['name']! as String,
      startMinutes: r['start_minutes']! as int,
      endMinutes: r['end_minutes']! as int,
      weekdays: {for (var day = 1; day <= 7; day++) if ((mask & (1 << (day - 1))) != 0) day},
      isActive: (r['is_active']! as int) == 1,
    );
  }

  @override
  Future<void> save(TeachingShift shift) async {
    if (shift.name.trim().isEmpty || shift.startMinutes < 0 ||
        shift.endMinutes > 1440 || shift.endMinutes <= shift.startMinutes ||
        shift.weekdays.isEmpty || shift.weekdays.any((d) => d < 1 || d > 7)) {
      throw ArgumentError('Los datos del turno no son válidos.');
    }
    final mask = shift.weekdays.fold<int>(0, (value, day) => value | (1 << (day - 1)));
    final now = _now();
    await _database.connection.runInsert(
      'INSERT INTO teaching_shifts(id,name,start_minutes,end_minutes,weekdays_mask,'
      'is_active,created_at,updated_at) VALUES(?,?,?,?,?,?,?,?) '
      'ON CONFLICT(id) DO UPDATE SET name=excluded.name,'
      'start_minutes=excluded.start_minutes,end_minutes=excluded.end_minutes,'
      'weekdays_mask=excluded.weekdays_mask,is_active=excluded.is_active,'
      'updated_at=excluded.updated_at',
      [shift.id.isEmpty ? _uuid.v4() : shift.id, shift.name.trim(),
        shift.startMinutes, shift.endMinutes, mask, shift.isActive ? 1 : 0, now, now],
    );
    _changes.add(null);
  }

  @override
  Future<void> setActive(String id, bool isActive) async {
    final count = await _database.connection.runUpdate(
      'UPDATE teaching_shifts SET is_active=?,updated_at=? WHERE id=?',
      [isActive ? 1 : 0, _now(), id],
    );
    if (count == 0) throw StateError('No existe el turno $id.');
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}
