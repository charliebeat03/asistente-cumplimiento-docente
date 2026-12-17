import 'package:docentrack/core/database/app_database.dart';
import 'package:docentrack/data/repositories/teaching_activity_repository.dart';
import 'package:docentrack/features/history/history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows an empty state when there are no activity records',
      (tester) async {
    final database = await AppDatabase.inMemory();
    final repository = LocalTeachingActivityRepository(database);

    await tester.pumpWidget(
      MaterialApp(
        home: HistoryPage(
          repository: repository,
          database: database,
          onImportComplete: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Historial'), findsOneWidget);
    expect(
      find.text('Todavía no hay actividad registrada.'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await repository.dispose();
    await database.close();
  });
}
