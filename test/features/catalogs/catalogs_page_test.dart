import 'package:docentrack/features/catalogs/catalogs_page.dart';
import 'package:docentrack/features/catalogs/data/in_memory_catalogs_store.dart';
import 'package:docentrack/features/catalogs/models/catalog_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Envuelve la pantalla con un formato de 24 horas fijo.
///
/// Así el selector de hora del formulario de turnos es determinista en las
/// pruebas y no depende del idioma del entorno.
Widget _app(CatalogsPage page) {
  return MaterialApp(
    home: page,
    builder: (context, child) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      );
    },
  );
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(Tab, label));
  await tester.pumpAndSettle();
}

/// Abre el menú de acciones de la primera tarjeta y elige una opción.
Future<void> _tapCardAction(WidgetTester tester, String label) async {
  await tester.tap(find.byType(PopupMenuButton<String>).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Elige una hora en el selector usando la entrada de texto.
Future<void> _pickTime(
  WidgetTester tester, {
  required String label,
  required String hour,
  required String minute,
}) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();

  final dialog = find.byType(TimePickerDialog);
  expect(dialog, findsOneWidget);

  await tester.tap(
    find.descendant(
      of: dialog,
      matching: find.byTooltip('Switch to input entry'),
    ),
  );
  await tester.pumpAndSettle();

  final fields = find.descendant(of: dialog, matching: find.byType(TextField));
  expect(fields, findsNWidgets(2));
  await tester.enterText(fields.at(0), hour);
  await tester.enterText(fields.at(1), minute);

  await tester.tap(find.descendant(of: dialog, matching: find.text('OK')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the four catalog tabs and seeded subjects', (
    tester,
  ) async {
    final store = InMemoryCatalogsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('Catálogos'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Asignaturas'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Grupos'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Tipos de actividad'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Turnos'), findsOneWidget);
    expect(find.text('Matemática'), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no records', (tester) async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('Sin asignaturas'), findsOneWidget);
    expect(
      find.text('Aún no hay registros. Usa el botón para crear el primero.'),
      findsOneWidget,
    );
  });

  testWidgets('validates the subject form before saving', (tester) async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Añadir asignatura'));
    await tester.pumpAndSettle();

    expect(find.text('Guardar'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('El nombre es obligatorio.'), findsOneWidget);
  });

  testWidgets('creates a subject from the form', (tester) async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Añadir asignatura'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Historia');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Historia'), findsOneWidget);
    expect(store.currentEntries(CatalogKind.subject), hasLength(1));
  });

  testWidgets('creates a group with description and without code', (
    tester,
  ) async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    await _openTab(tester, 'Grupos');
    await tester.tap(find.text('Añadir grupo'));
    await tester.pumpAndSettle();

    expect(find.text('Código (opcional)'), findsNothing);
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), '10mo B');
    await tester.enterText(fields.at(1), 'Décimo grado, sección B');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('10mo B'), findsOneWidget);
    final groups = store.currentEntries(CatalogKind.group);
    expect(groups, hasLength(1));
    expect(groups.single.description, 'Décimo grado, sección B');
  });

  testWidgets('creates an activity type from the form', (tester) async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    await _openTab(tester, 'Tipos de actividad');
    await tester.tap(find.text('Añadir tipo de actividad'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'Evaluación');
    await tester.enterText(fields.at(1), 'Examen escrito');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Evaluación'), findsOneWidget);
    expect(store.currentEntries(CatalogKind.activityType), hasLength(1));
  });

  testWidgets('edits an existing subject', (tester) async {
    final store = InMemoryCatalogsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    await _tapCardAction(tester, 'Editar');

    await tester.enterText(
      find.byType(TextFormField).first,
      'Matemática avanzada',
    );
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Matemática avanzada'), findsOneWidget);
    final subjects = store.currentEntries(CatalogKind.subject);
    expect(subjects, hasLength(2));
    expect(subjects.first.name, 'Matemática avanzada');
  });

  testWidgets('deactivates and reactivates a subject', (tester) async {
    final store = InMemoryCatalogsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    // Cancelar la desactivación no cambia el estado.
    await _tapCardAction(tester, 'Desactivar');
    expect(find.text('¿Desactivar asignatura?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(store.currentEntries(CatalogKind.subject), hasLength(2));
    expect(find.textContaining('Inactiva'), findsNothing);

    // Confirmar la desactivación oculta el registro de los activos.
    await _tapCardAction(tester, 'Desactivar');
    await tester.tap(find.widgetWithText(FilledButton, 'Desactivar'));
    await tester.pumpAndSettle();
    expect(store.currentEntries(CatalogKind.subject), hasLength(1));
    expect(find.textContaining('Inactiva'), findsOneWidget);

    // Reactivar no pide confirmación.
    await _tapCardAction(tester, 'Activar');
    expect(store.currentEntries(CatalogKind.subject), hasLength(2));
    expect(find.textContaining('Inactiva'), findsNothing);
  });

  testWidgets('shows the shift empty state and validates the form', (
    tester,
  ) async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    await _openTab(tester, 'Turnos');
    expect(find.text('Sin turnos'), findsOneWidget);

    await tester.tap(find.text('Añadir turno').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Nocturno');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Selecciona la hora de inicio.'), findsOneWidget);
    expect(store.currentShifts(includeInactive: true), isEmpty);
  });

  testWidgets('creates a shift with custom hours and weekdays', (tester) async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    await _openTab(tester, 'Turnos');
    await tester.tap(find.text('Añadir turno').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Vespertino');
    await _pickTime(tester, label: 'Inicio', hour: '13', minute: '00');
    await _pickTime(tester, label: 'Fin', hour: '17', minute: '30');

    // Sin días seleccionados el formulario no guarda.
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Selecciona al menos un día.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'L'));
    await tester.tap(find.widgetWithText(FilterChip, 'M'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Vespertino'), findsOneWidget);
    expect(find.textContaining('13:00 – 17:30'), findsOneWidget);

    final shifts = store.currentShifts();
    expect(shifts, hasLength(1));
    expect(shifts.single.startMinutes, 13 * 60);
    expect(shifts.single.endMinutes, 17 * 60 + 30);
    expect(shifts.single.weekdays, {1, 2});
  });

  testWidgets('edits and deactivates an existing shift', (tester) async {
    final store = InMemoryCatalogsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(_app(CatalogsPage(store: store)));
    await tester.pumpAndSettle();

    await _openTab(tester, 'Turnos');
    await _tapCardAction(tester, 'Editar');

    await tester.enterText(find.byType(TextFormField).first, 'Diurno');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(store.currentShifts().single.name, 'Diurno');

    await _tapCardAction(tester, 'Desactivar');
    expect(find.text('¿Desactivar turno?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Desactivar'));
    await tester.pumpAndSettle();

    expect(store.currentShifts(), isEmpty);
    expect(
      store.currentShifts(includeInactive: true).single.isActive,
      isFalse,
    );
    expect(find.textContaining('Inactivo'), findsOneWidget);
  });
}
