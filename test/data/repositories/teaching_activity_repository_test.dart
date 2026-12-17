import 'package:docentrack/core/database/app_database.dart';
import 'package:docentrack/core/domain/activity_status.dart';
import 'package:docentrack/data/models/activity_models.dart';
import 'package:docentrack/data/repositories/teaching_activity_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late LocalTeachingActivityRepository repository;
  final start = DateTime.utc(2026, 12, 16, 8);

  setUp(() async {
    database = await AppDatabase.inMemory();
    repository = LocalTeachingActivityRepository(database);
    await database.connection.runInsert(
      'INSERT INTO subjects(id,name,created_at,updated_at) VALUES(?,?,?,?)',
      [
        'subject-1',
        'Matemática',
        start.toIso8601String(),
        start.toIso8601String()
      ],
    );
    await database.connection.runInsert(
      'INSERT INTO student_groups(id,name,created_at,updated_at) VALUES(?,?,?,?)',
      ['group-1', '10mo A', start.toIso8601String(), start.toIso8601String()],
    );
    await database.connection.runInsert(
      'INSERT INTO activity_types(id,name,created_at,updated_at) VALUES(?,?,?,?)',
      ['type-1', 'Clase', start.toIso8601String(), start.toIso8601String()],
    );
  });

  tearDown(() async {
    await repository.dispose();
    await database.close();
  });

  TeachingActivity activity(String id) => TeachingActivity(
        id: id,
        plannedStart: start,
        subjectId: 'subject-1',
        groupId: 'group-1',
        activityTypeId: 'type-1',
        status: ActivityStatus.inProgress,
        createdAt: start,
        updatedAt: start,
      );

  ActivityEvidence evidence(
    String activityId,
    DateTime confirmedAt, {
    double latitude = 20,
  }) =>
      ActivityEvidence(
        id: 'evidence-$activityId',
        activityId: activityId,
        confirmedAt: confirmedAt,
        latitude: latitude,
        longitude: -75,
        locationCapturedAt: confirmedAt,
        confirmationType: ConfirmationType.late,
      );

  test('confirmation exactly at three hours is classified on time', () async {
    await repository.create(activity('on-time'));
    await repository.recordConfirmation(
      activity('on-time'),
      evidence('on-time', start.add(const Duration(hours: 3))),
    );

    expect(
      (await repository.getById('on-time'))?.status,
      ActivityStatus.completedOnTime,
    );
    final evidenceRows = await database.connection.runSelect(
      'SELECT confirmation_type FROM activity_evidences WHERE activity_id=?',
      ['on-time'],
    );
    expect(evidenceRows.single['confirmation_type'], 'onTime');
    final evidenceItems = await repository.getEvidence('on-time');
    expect(evidenceItems.single.confirmationType, ConfirmationType.onTime);
    final history = await repository.watchHistory('on-time').first;
    expect(history.last.newStatus, ActivityStatus.completedOnTime);
  });

  test('confirmation after three hours is classified late', () async {
    await repository.create(activity('late'));
    await repository.recordConfirmation(
      activity('late'),
      evidence('late', start.add(const Duration(hours: 3, seconds: 1))),
    );

    expect(
      (await repository.getById('late'))?.status,
      ActivityStatus.completedLate,
    );
  });

  test('expiry changes status to awaiting confirmation, never notExecuted',
      () async {
    await repository.create(activity('expired'));
    final changed = await repository.refreshExpiredUnconfirmed(
      now: start.add(const Duration(hours: 3, seconds: 1)),
    );

    expect(changed, 1);
    expect(
      (await repository.getById('expired'))?.status,
      ActivityStatus.awaitingOnTimeConfirmation,
    );
    final events = await database.connection.runSelect(
      'SELECT new_status,source FROM activity_status_events WHERE activity_id=? '
      'AND new_status=?',
      ['expired', 'awaitingOnTimeConfirmation'],
    );
    expect(events.last['new_status'], 'awaitingOnTimeConfirmation');
    expect(events.last['source'], 'system');
    expect(events.any((row) => row['new_status'] == 'notExecuted'), isFalse);
  });

  test('failed evidence insertion rolls back the status transition', () async {
    await repository.create(activity('rollback'));

    await expectLater(
      repository.recordConfirmation(
        activity('rollback'),
        evidence('rollback', start.add(const Duration(hours: 1)),
            latitude: 120),
      ),
      throwsA(anything),
    );

    expect(
      (await repository.getById('rollback'))?.status,
      ActivityStatus.inProgress,
    );
    final evidenceRows = await database.connection.runSelect(
      'SELECT id FROM activity_evidences WHERE activity_id=?',
      ['rollback'],
    );
    expect(evidenceRows, isEmpty);
    final events = await database.connection.runSelect(
      'SELECT id FROM activity_status_events WHERE activity_id=?',
      ['rollback'],
    );
    expect(events, hasLength(1));
  });

  test('persists explicit reported outcomes with real report timestamps',
      () async {
    await repository.create(activity('declared-no'));
    final noReportedAt =
        DateTime.now().toUtc().add(const Duration(minutes: 1));
    await repository.recordReportedOutcome(
      'declared-no',
      wasExecuted: false,
      reportedAt: noReportedAt,
    );
    expect(
      (await repository.getById('declared-no'))?.status,
      ActivityStatus.notExecuted,
    );
    final noHistory = await repository.watchHistory('declared-no').first;
    expect(noHistory.last.source.name, 'user');
    expect(noHistory.last.occurredAt, noReportedAt);

    await repository.create(activity('declared-late'));
    await repository.recordReportedOutcome(
      'declared-late',
      wasExecuted: true,
      reportedAt: DateTime.now().toUtc().add(const Duration(minutes: 1)),
    );
    expect(
      (await repository.getById('declared-late'))?.status,
      ActivityStatus.completedLate,
    );
  });

  test('does not allow a second final outcome declaration', () async {
    await repository.create(activity('single-report'));
    await repository.recordReportedOutcome(
      'single-report',
      wasExecuted: false,
      reportedAt: start.add(const Duration(hours: 1)),
    );
    await expectLater(
      repository.recordReportedOutcome(
        'single-report',
        wasExecuted: true,
        reportedAt: start.add(const Duration(hours: 2)),
      ),
      throwsStateError,
    );
  });
}
