import 'package:docentrack/core/database/app_database.dart';
import 'package:docentrack/core/domain/activity_status.dart';
import 'package:docentrack/data/models/activity_models.dart';
import 'package:docentrack/data/repositories/teaching_activity_repository.dart';
import 'package:docentrack/features/schedule/schedule_page.dart';
import 'package:docentrack/features/notifications/local_notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows calendar and changes the visible month', (tester) async {
    final database = await AppDatabase.inMemory();
    final repository = LocalTeachingActivityRepository(database);
    await tester.pumpWidget(MaterialApp(
      home: SchedulePage(
          repository: repository, notifications: LocalNotificationService()),
    ));
    await tester.pumpAndSettle();

    final listScrollable = find.byType(Scrollable).first;
    expect(find.text('Calendario docente'), findsOneWidget);

    final now = DateTime.now();
    final nextMonth = DateTime(now.year, now.month + 1);
    const monthNames = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];

    await tester.tap(find.byTooltip('Mes siguiente'));
    await tester.pumpAndSettle();
    expect(
      find.text(
          monthNames[nextMonth.month - 1] + ' ' + nextMonth.year.toString()),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.textContaining('Actividades del '),
      250,
      scrollable: listScrollable,
    );
    expect(find.textContaining('Actividades del '), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await repository.dispose();
    await database.close();
  });

  testWidgets('shows an empty state when selected day has no activities',
      (tester) async {
    final database = await AppDatabase.inMemory();
    final repository = LocalTeachingActivityRepository(database);
    await tester.pumpWidget(MaterialApp(
      home: SchedulePage(
        repository: repository,
        notifications: LocalNotificationService(),
      ),
    ));
    await tester.pumpAndSettle();

    final listScrollable = find.byType(Scrollable).first;
    final dayTwo = find
        .descendant(
          of: find.byType(GridView),
          matching: find.text('2'),
        )
        .first;
    await tester.tap(dayTwo);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('No hay actividades registradas para este día.'),
      250,
      scrollable: listScrollable,
    );
    expect(
      find.text('No hay actividades registradas para este día.'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await repository.dispose();
    await database.close();
  });

  testWidgets('cancels an activity from the calendar with an audited reason',
      (tester) async {
    final database = await AppDatabase.inMemory();
    final repository = LocalTeachingActivityRepository(database);
    final now = DateTime.now().toUtc().toIso8601String();
    await database.connection.runInsert(
      'INSERT INTO subjects(id,name,created_at,updated_at) VALUES(?,?,?,?)',
      ['subject-cancel', 'Historia', now, now],
    );
    await database.connection.runInsert(
      'INSERT INTO student_groups(id,name,created_at,updated_at) '
      'VALUES(?,?,?,?)',
      ['group-cancel', '10mo B', now, now],
    );
    await database.connection.runInsert(
      'INSERT INTO activity_types(id,name,created_at,updated_at) '
      'VALUES(?,?,?,?)',
      ['type-cancel', 'Seminario', now, now],
    );
    final today = DateTime.now();
    await repository.create(
      TeachingActivity(
        id: 'to-cancel',
        plannedStart: DateTime(today.year, today.month, today.day, 9),
        subjectId: 'subject-cancel',
        groupId: 'group-cancel',
        activityTypeId: 'type-cancel',
        status: ActivityStatus.inProgress,
        createdAt: today,
        updatedAt: today,
      ),
    );

    await tester.pumpWidget(MaterialApp(
      home: SchedulePage(
        repository: repository,
        notifications: LocalNotificationService(),
      ),
    ));
    await tester.pumpAndSettle();

    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byTooltip('Acciones de la actividad'),
      200,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.byTooltip('Acciones de la actividad'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Acciones de la actividad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar actividad'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Paro técnico');
    await tester.tap(find.text('Confirmar cancelación'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      (await repository.getById('to-cancel'))?.status,
      ActivityStatus.cancelled,
    );
    final history = await repository.watchHistory('to-cancel').first;
    expect(history.last.newStatus, ActivityStatus.cancelled);
    expect(history.last.reason, 'Paro técnico');

    await tester.pumpWidget(const SizedBox.shrink());
    await repository.dispose();
    await database.close();
  });
}
