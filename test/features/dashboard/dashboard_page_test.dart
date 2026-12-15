import 'package:docentrack/features/dashboard/dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'shows dashboard summary and upcoming activities',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: DashboardPage()));

      expect(find.text('Resumen docente'), findsOneWidget);
      expect(find.text('Tu cumplimiento'), findsOneWidget);
      expect(find.text('Programadas'), findsOneWidget);
      expect(find.text('Confirmadas'), findsOneWidget);
      expect(find.text('Próximas actividades'), findsOneWidget);
      expect(find.text('Matemática'), findsOneWidget);
    },
  );
}
