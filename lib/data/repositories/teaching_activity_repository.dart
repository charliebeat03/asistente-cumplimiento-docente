import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/domain/activity_status.dart';
import '../../core/domain/confirmation_policy.dart';
import '../models/activity_models.dart';
import '../models/date_time_codec.dart';

abstract interface class TeachingActivityRepository {
  Stream<List<TeachingActivity>> watchRange(DateTime from, DateTime to);
  Future<TeachingActivity?> getById(String id);
  Future<String> create(TeachingActivity activity);
  Future<void> update(TeachingActivity activity);
  Future<void> cancel(String id, {String? reason});
  Future<void> recordConfirmation(
      TeachingActivity activity, ActivityEvidence evidence);
  Future<void> recordReportedOutcome(
    String id, {
    required bool wasExecuted,
    DateTime? reportedAt,
    String? reason,
  });
  Future<int> refreshExpiredUnconfirmed({DateTime? now});
  Stream<List<ActivityStatusEvent>> watchHistory(String activityId);
  Future<List<ActivityEvidence>> getEvidence(String activityId);
}

/// Persistencia de actividades. Las transiciones de estado y su evento de
/// auditoría se escriben en la misma transacción SQLite.
class LocalTeachingActivityRepository implements TeachingActivityRepository {
  LocalTeachingActivityRepository(this._database);

  final AppDatabase _database;
  final _uuid = const Uuid();
  final _changes = StreamController<void>.broadcast();

  String _iso(DateTime value) => DateTimeCodec.toUtcIso(value);
  DateTime _date(Object? value) => DateTimeCodec.fromUtcIso(value! as String);

  TeachingActivity _fromRow(Map<String, Object?> row) => TeachingActivity(
        id: row['id']! as String,
        plannedStart: _date(row['planned_start']),
        plannedEnd:
            row['planned_end'] == null ? null : _date(row['planned_end']),
        subjectId: row['subject_id']! as String,
        groupId: row['group_id']! as String,
        activityTypeId: row['activity_type_id']! as String,
        shiftId: row['shift_id'] as String?,
        description: row['description'] as String?,
        status: ActivityStatus.values.byName(row['status']! as String),
        createdAt: _date(row['created_at']),
        updatedAt: _date(row['updated_at']),
      );

  static const _select =
      'SELECT id,planned_start,planned_end,subject_id,group_id,'
      'activity_type_id,shift_id,description,status,created_at,updated_at '
      'FROM teaching_activities';

  @override
  Stream<List<TeachingActivity>> watchRange(DateTime from, DateTime to) async* {
    yield await _range(from, to);
    yield* _changes.stream.asyncMap((_) => _range(from, to));
  }

  Future<List<TeachingActivity>> _range(DateTime from, DateTime to) async {
    final rows = await _database.connection.runSelect(
      '$_select WHERE planned_start >= ? AND planned_start < ? ORDER BY planned_start',
      [_iso(from), _iso(to)],
    );
    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<TeachingActivity?> getById(String id) async {
    final rows = await _database.connection.runSelect(
      '$_select WHERE id = ?',
      [id],
    );
    return rows.isEmpty ? null : _fromRow(rows.single);
  }

  @override
  Future<String> create(TeachingActivity activity) async {
    final id = activity.id.isEmpty ? _uuid.v4() : activity.id;
    final now = _iso(DateTime.now());
    await _database.transaction(() async {
      await _database.connection.runInsert(
        'INSERT INTO teaching_activities(id,planned_start,planned_end,subject_id,'
        'group_id,activity_type_id,shift_id,description,status,created_at,updated_at) '
        'VALUES(?,?,?,?,?,?,?,?,?,?,?)',
        [
          id,
          _iso(activity.plannedStart),
          activity.plannedEnd == null ? null : _iso(activity.plannedEnd!),
          activity.subjectId,
          activity.groupId,
          activity.activityTypeId,
          activity.shiftId,
          activity.description,
          activity.status.name,
          now,
          now
        ],
      );
      await _insertEvent(id, null, activity.status, DateTime.now(), null,
          StatusEventSource.user);
    });
    _changes.add(null);
    return id;
  }

  @override
  Future<void> update(TeachingActivity activity) async {
    final now = DateTime.now().toUtc();
    await _database.transaction(() async {
      final existing = await getById(activity.id);
      if (existing == null) {
        throw StateError('No existe la actividad ${activity.id}.');
      }
      await _database.connection.runUpdate(
        'UPDATE teaching_activities SET planned_start=?,planned_end=?,subject_id=?,'
        'group_id=?,activity_type_id=?,shift_id=?,description=?,status=?,updated_at=? '
        'WHERE id=?',
        [
          _iso(activity.plannedStart),
          activity.plannedEnd == null ? null : _iso(activity.plannedEnd!),
          activity.subjectId,
          activity.groupId,
          activity.activityTypeId,
          activity.shiftId,
          activity.description,
          activity.status.name,
          _iso(now),
          activity.id
        ],
      );
      if (existing.status != activity.status) {
        await _insertEvent(activity.id, existing.status, activity.status, now,
            null, StatusEventSource.user);
      }
    });
    _changes.add(null);
  }

  @override
  Future<void> cancel(String id, {String? reason}) async {
    final now = DateTime.now().toUtc();
    var changed = false;
    await _database.transaction(() async {
      final existing = await getById(id);
      if (existing == null) {
        throw StateError('No existe la actividad $id.');
      }
      if (existing.status == ActivityStatus.cancelled) {
        return;
      }
      await _database.connection.runUpdate(
        'UPDATE teaching_activities SET status=?,updated_at=? WHERE id=?',
        [ActivityStatus.cancelled.name, _iso(now), id],
      );
      await _insertEvent(id, existing.status, ActivityStatus.cancelled, now,
          reason, StatusEventSource.user);
      changed = true;
    });
    if (changed) _changes.add(null);
  }

  @override
  Future<void> recordConfirmation(
      TeachingActivity activity, ActivityEvidence evidence) async {
    if (activity.id != evidence.activityId) {
      throw ArgumentError(
          'La evidencia debe pertenecer a la actividad indicada.');
    }
    final now = DateTime.now().toUtc();
    await _database.transaction(() async {
      final existing = await getById(activity.id);
      if (existing == null) {
        throw StateError('No existe la actividad ${activity.id}.');
      }
      final alreadyConfirmed = await _database.connection.runSelect(
        'SELECT 1 FROM activity_evidences WHERE activity_id=? LIMIT 1',
        [activity.id],
      );
      if (alreadyConfirmed.isNotEmpty) {
        throw StateError('La actividad ya tiene una evidencia registrada.');
      }
      if (existing.status == ActivityStatus.cancelled ||
          existing.status == ActivityStatus.completedOnTime ||
          existing.status == ActivityStatus.completedLate ||
          existing.status == ActivityStatus.notExecuted) {
        throw StateError(
          'La actividad ya tiene un resultado definitivo o está cancelada.',
        );
      }
      final classified = ConfirmationPolicy.classifyConfirmation(
        plannedStart: existing.plannedStart,
        confirmedAt: evidence.confirmedAt,
      );
      final confirmationType = classified == ActivityStatus.completedOnTime
          ? ConfirmationType.onTime
          : ConfirmationType.late;
      await _database.connection.runInsert(
        'INSERT INTO activity_evidences(id,activity_id,confirmed_at,latitude,longitude,'
        'accuracy_meters,location_captured_at,photo_path,notes,confirmation_type,created_at) '
        'VALUES(?,?,?,?,?,?,?,?,?,?,?)',
        [
          evidence.id.isEmpty ? _uuid.v4() : evidence.id,
          evidence.activityId,
          _iso(evidence.confirmedAt),
          evidence.latitude,
          evidence.longitude,
          evidence.accuracyMeters,
          _iso(evidence.locationCapturedAt),
          evidence.photoPath,
          evidence.notes,
          confirmationType.name,
          _iso(now)
        ],
      );
      await _database.connection.runUpdate(
        'UPDATE teaching_activities SET status=?,updated_at=? WHERE id=?',
        [classified.name, _iso(now), activity.id],
      );
      await _insertEvent(
          activity.id,
          existing.status,
          classified,
          now,
          confirmationType == ConfirmationType.late
              ? 'Confirmación posterior al plazo'
              : null,
          StatusEventSource.user);
    });
    _changes.add(null);
  }

  /// Persiste una declaración explícita del profesor y su marca temporal.
  /// El vencimiento por sí solo nunca produce el estado notExecuted.
  @override
  Future<void> recordReportedOutcome(
    String id, {
    required bool wasExecuted,
    DateTime? reportedAt,
    String? reason,
  }) async {
    final instant = (reportedAt ?? DateTime.now()).toUtc();
    await _database.transaction(() async {
      final existing = await getById(id);
      if (existing == null) {
        throw StateError('No existe la actividad $id.');
      }
      if (existing.status == ActivityStatus.cancelled ||
          existing.status == ActivityStatus.completedOnTime ||
          existing.status == ActivityStatus.completedLate ||
          existing.status == ActivityStatus.notExecuted) {
        throw StateError('La actividad ya tiene un resultado definitivo.');
      }
      final next = ConfirmationPolicy.classifyReportedOutcome(
        plannedStart: existing.plannedStart,
        reportedAt: instant,
        wasExecuted: wasExecuted,
      );
      await _database.connection.runUpdate(
        'UPDATE teaching_activities SET status=?,updated_at=? WHERE id=?',
        [next.name, _iso(instant), id],
      );
      await _insertEvent(
        id,
        existing.status,
        next,
        instant,
        reason ??
            (wasExecuted
                ? 'El profesor declaró que la actividad se ejecutó.'
                : 'El profesor declaró que la actividad no se ejecutó.'),
        StatusEventSource.user,
      );
    });
    _changes.add(null);
  }

  /// Marca como "sin confirmar en plazo" las actividades cuyo límite de tres
  /// horas ya venció y que aún no tienen evidencia. Nunca marca no ejecutada.
  /// Devuelve la cantidad de actividades actualizadas.
  @override
  Future<int> refreshExpiredUnconfirmed({DateTime? now}) async {
    final instant = (now ?? DateTime.now()).toUtc();
    final cutoff = instant.subtract(ConfirmationPolicy.allowedWindow);
    var changed = 0;

    await _database.transaction(() async {
      final rows = await _database.connection.runSelect(
        "SELECT id,status FROM teaching_activities "
        "WHERE planned_start < ? AND status IN ('scheduled','upcoming','inProgress') "
        "AND NOT EXISTS (SELECT 1 FROM activity_evidences e "
        "WHERE e.activity_id = teaching_activities.id)",
        [_iso(cutoff)],
      );
      for (final row in rows) {
        final previous = ActivityStatus.values.byName(row['status']! as String);
        final id = row['id']! as String;
        await _database.connection.runUpdate(
          'UPDATE teaching_activities SET status=?,updated_at=? WHERE id=?',
          [ActivityStatus.awaitingOnTimeConfirmation.name, _iso(instant), id],
        );
        await _insertEvent(
          id,
          previous,
          ActivityStatus.awaitingOnTimeConfirmation,
          instant,
          'Venció el plazo de confirmación sin evidencia',
          StatusEventSource.system,
        );
        changed++;
      }
    });
    if (changed > 0) _changes.add(null);
    return changed;
  }

  @override
  Stream<List<ActivityStatusEvent>> watchHistory(String activityId) async* {
    yield await _loadHistory(activityId);
    yield* _changes.stream.asyncMap((_) => _loadHistory(activityId));
  }

  Future<List<ActivityStatusEvent>> _loadHistory(String activityId) async {
    final rows = await _database.connection.runSelect(
      'SELECT id,activity_id,previous_status,new_status,occurred_at,reason,source '
      'FROM activity_status_events WHERE activity_id=? ORDER BY occurred_at,id',
      [activityId],
    );
    return rows
        .map((row) => ActivityStatusEvent(
              id: row['id']! as String,
              activityId: row['activity_id']! as String,
              previousStatus: row['previous_status'] == null
                  ? null
                  : ActivityStatus.values
                      .byName(row['previous_status']! as String),
              newStatus:
                  ActivityStatus.values.byName(row['new_status']! as String),
              occurredAt: _date(row['occurred_at']),
              reason: row['reason'] as String?,
              source: StatusEventSource.values.byName(row['source']! as String),
            ))
        .toList(growable: false);
  }

  @override
  Future<List<ActivityEvidence>> getEvidence(String activityId) async {
    final rows = await _database.connection.runSelect(
      'SELECT id,activity_id,confirmed_at,latitude,longitude,accuracy_meters,'
      'location_captured_at,photo_path,notes,confirmation_type '
      'FROM activity_evidences WHERE activity_id=? ORDER BY confirmed_at,id',
      [activityId],
    );
    return rows
        .map((row) => ActivityEvidence(
              id: row['id']! as String,
              activityId: row['activity_id']! as String,
              confirmedAt: _date(row['confirmed_at']),
              latitude: (row['latitude']! as num).toDouble(),
              longitude: (row['longitude']! as num).toDouble(),
              accuracyMeters: (row['accuracy_meters'] as num?)?.toDouble(),
              locationCapturedAt: _date(row['location_captured_at']),
              photoPath: row['photo_path'] as String?,
              notes: row['notes'] as String?,
              confirmationType: ConfirmationType.values.byName(
                row['confirmation_type']! as String,
              ),
            ))
        .toList(growable: false);
  }

  Future<void> _insertEvent(
    String activityId,
    ActivityStatus? previous,
    ActivityStatus next,
    DateTime occurredAt,
    String? reason,
    StatusEventSource source,
  ) async {
    await _database.connection.runInsert(
      'INSERT INTO activity_status_events(id,activity_id,previous_status,new_status,'
      'occurred_at,reason,source) VALUES(?,?,?,?,?,?,?)',
      [
        _uuid.v4(),
        activityId,
        previous?.name,
        next.name,
        _iso(occurredAt),
        reason,
        source.name
      ],
    );
  }

  /// Notifica a las vistas cuando un servicio externo modifica SQLite.
  void notifyExternalChanges() => _changes.add(null);

  Future<void> dispose() => _changes.close();
}
