import 'package:docentrack/app/app_destination.dart';
import 'package:docentrack/app/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildSubject() {
    return MaterialApp(
      home: AppShell(
        pages: const [
          Center(child: Text('home-page')),
          Center(child: Text('schedule-page')),
          Center(child: Text('catalogs-page')),
          Center(child: Text('statistics-page')),
          Center(child: Text('history-page')),
        ],
      ),
    );
  }

  testWidgets('starts on the home destination', (tester) async {
    await tester.pumpWidget(buildSubject());

    expect(find.text('home-page'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('changes destination and keeps page state in the stack',
      (tester) async {
    await tester.pumpWidget(buildSubject());

    await tester.tap(find.text('Calendario').last);
    await tester.pumpAndSettle();

    expect(find.text('schedule-page'), findsOneWidget);
    expect(find.text('Calendario'), findsOneWidget);

    await tester.tap(find.text('Historial').last);
    await tester.pumpAndSettle();

    expect(find.text('history-page'), findsOneWidget);
  });

  testWidgets('supports an initial destination', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          initialDestination: AppDestination.catalogs,
          pages: const [
            Text('home-page'),
            Text('schedule-page'),
            Text('catalogs-page'),
            Text('statistics-page'),
            Text('history-page'),
          ],
        ),
      ),
    );

    expect(find.text('catalogs-page'), findsOneWidget);
    expect(find.text('Catálogos'), findsOneWidget);
  });
}
