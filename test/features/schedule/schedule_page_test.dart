import 'package:docentrack/features/schedule/schedule_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows calendar and changes the visible month', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SchedulePage()));

    expect(find.text('Calendario'), findsOneWidget);
    expect(find.text('Actividades del día'), findsOneWidget);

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
      find.text('${monthNames[nextMonth.month - 1]} ${nextMonth.year}'),
      findsOneWidget,
    );
  });

  testWidgets(
    'shows empty state when selected day has no demo activities',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SchedulePage()));

      await tester.tap(find.bySemanticsLabel('Día 2'));
      await tester.pumpAndSettle();

      expect(find.text('No hay actividades para este día'), findsOneWidget);
    },
  );
}
