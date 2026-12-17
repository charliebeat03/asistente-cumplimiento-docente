import 'package:docentrack/core/database/app_database.dart';
import 'package:docentrack/data/repositories/teaching_activity_repository.dart';
import 'package:docentrack/features/dashboard/dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows dashboard metrics from the local repository',
      (tester) async {
    final database = await AppDatabase.inMemory();
    final repository = LocalTeachingActivityRepository(database);
    await tester.pumpWidget(MaterialApp(
      home: DashboardPage(repository: repository),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Resumen docente'), findsOneWidget);
    expect(find.text('Tu cumplimiento'), findsOneWidget);
    expect(find.text('Programadas'), findsOneWidget);
    expect(find.text('Ejecutadas'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No hay actividades registradas para hoy.'),
      250,
    );
    expect(
      find.text('No hay actividades registradas para hoy.'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await repository.dispose();
    await database.close();
  });
}
