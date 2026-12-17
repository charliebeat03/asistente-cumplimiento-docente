import 'package:docentrack/core/database/app_database.dart';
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
}
