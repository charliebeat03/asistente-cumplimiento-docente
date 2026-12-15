import 'package:docentrack/features/schedule/schedule_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'shows calendar and allows changing the visible month',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SchedulePage()));

      expect(find.text('Calendario'), findsOneWidget);
      expect(find.text('Actividades del día'), findsOneWidget);

      final initialMonth = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.text.contains(DateTime.now().year.toString()),
        ).first,
      ).data;

      await tester.tap(find.byTooltip('Mes siguiente'));
      await tester.pumpAndSettle();

      final nextMonth = tester.widget<Text>(
        find.byWidgetPredicate(
          (widget) => widget is Text &&
              widget.text.contains(DateTime.now().year.toString()),
        ).first,
      ).data;

      expect(nextMonth, isNot(initialMonth));
    },
  );

  testWidgets(
    'shows an empty state for a day without demo activities',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SchedulePage()));

      final dayTwo = find.bySemanticsLabel('Día 2');
      await tester.tap(dayTwo);
      await tester.pumpAndSettle();

      expect(find.text('No hay actividades para este día'), findsOneWidget);
    },
  );
}
