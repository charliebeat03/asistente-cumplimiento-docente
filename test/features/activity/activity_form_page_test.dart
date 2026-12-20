import 'package:docentrack/core/database/app_database.dart';
import 'package:docentrack/core/domain/activity_status.dart';
import 'package:docentrack/data/models/activity_models.dart';
import 'package:docentrack/data/repositories/teaching_activity_repository.dart';
import 'package:docentrack/features/activity/activity_form_page.dart';
import 'package:docentrack/features/notifications/local_notification_service.dart';
import 'package:docentrack/features/catalogs/data/in_memory_catalogs_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('explains that catalogs are required before creating activities',
      (tester) async {
    final database = await AppDatabase.inMemory();
    final repository = LocalTeachingActivityRepository(database);
    final catalogs = InMemoryCatalogsStore(seed: false);

    await tester.pumpWidget(
      MaterialApp(
        home: ActivityFormPage(
          repository: repository,
          catalogs: catalogs,
          notifications: LocalNotificationService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nueva actividad'), findsOneWidget);
    expect(
      find.textContaining('Antes de crear actividades'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await catalogs.dispose();
    await repository.dispose();
    await database.close();
  });

  testWidgets('editing keeps the planned end even if reminders fail',
      (tester) async {
    final repository = _RecordingActivityRepository();
    final catalogs = InMemoryCatalogsStore();
    final start = DateTime(2026, 12, 16, 8);
    final end = DateTime(2026, 12, 16, 9, 30);
    final activity = TeachingActivity(
      id: 'activity-edit',
      plannedStart: start,
      plannedEnd: end,
      subjectId: 'subject-demo-1',
      groupId: 'group-demo-1',
      activityTypeId: 'type-demo-1',
      status: ActivityStatus.scheduled,
      createdAt: start,
      updatedAt: start,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ActivityFormPage(
                        repository: repository,
                        catalogs: catalogs,
                        notifications: LocalNotificationService(),
                        initialActivity: activity,
                      ),
                    ),
                  );
                },
                child: const Text('Abrir formulario'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir formulario'));
    await tester.pumpAndSettle();

    final saveButton = find.text('Guardar cambios');
    await tester.scrollUntilVisible(
      saveButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(repository.updated, isNotNull);
    expect(repository.updated!.plannedEnd, end);
    expect(find.text('Abrir formulario'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await catalogs.dispose();
  });
}

class _RecordingActivityRepository implements TeachingActivityRepository {
  TeachingActivity? updated;

  @override
  Future<void> update(TeachingActivity activity) async {
    updated = activity;
  }

  @override
  Future<String> create(TeachingActivity activity) async => activity.id;

  @override
  Future<TeachingActivity?> getById(String id) async => null;

  @override
  Stream<List<TeachingActivity>> watchRange(DateTime from, DateTime to) =>
      Stream.value(const []);

  @override
  Stream<List<ActivityStatusEvent>> watchHistory(String activityId) =>
      Stream.value(const []);

  @override
  Future<List<ActivityEvidence>> getEvidence(String activityId) async =>
      const [];

  @override
  Future<void> cancel(String id, {String? reason}) async {}

  @override
  Future<void> recordConfirmation(
    TeachingActivity activity,
    ActivityEvidence evidence,
  ) async {}

  @override
  Future<void> recordReportedOutcome(
    String id, {
    required bool wasExecuted,
    DateTime? reportedAt,
    String? reason,
  }) async {}

  @override
  Future<int> refreshExpiredUnconfirmed({DateTime? now}) async => 0;
}
