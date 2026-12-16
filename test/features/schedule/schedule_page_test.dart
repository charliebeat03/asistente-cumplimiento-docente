import 'package:docentrack/features/schedule/schedule_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows calendar and changes the visible month', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SchedulePage()));
    final listScrollable = find.byType(Scrollable).first;

    expect(find.text('Calendario'), findsOneWidget);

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

    await tester.scrollUntilVisible(
      find.text('Actividades del día'),
      250,
      scrollable: listScrollable,
    );
    expect(find.text('Actividades del día'), findsOneWidget);
  });

  testWidgets(
    'shows empty state when selected day has no demo activities',
    (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(semantics.dispose);

      await tester.pumpWidget(const MaterialApp(home: SchedulePage()));
      final listScrollable = find.byType(Scrollable).first;

      final dayTwo = find.bySemanticsLabel('Día 2');
      await tester.scrollUntilVisible(
        dayTwo,
        200,
        scrollable: listScrollable,
      );
      await tester.tap(dayTwo);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('No hay actividades para este día'),
        250,
        scrollable: listScrollable,
      );
      expect(find.text('No hay actividades para este día'), findsOneWidget);
    },
  );
}
