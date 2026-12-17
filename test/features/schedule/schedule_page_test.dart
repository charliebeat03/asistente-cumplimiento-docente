import 'package:docentrack/core/database/app_database.dart';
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
}
