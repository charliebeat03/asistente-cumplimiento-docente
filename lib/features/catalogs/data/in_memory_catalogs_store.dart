import 'dart:async';

import '../models/catalog_models.dart';
import 'catalogs_store.dart';

/// Fuente **temporal** de datos de demostración para catálogos.
///
/// No es una solución final ni la fuente de verdad del sistema. Existe porque
/// `docs/teamwork/inicio-modulos.md` permite fixtures iniciales mientras Iván
/// publica los repositorios SQLite/Drift. Carlos la sustituirá, al componer la
/// aplicación, por un adaptador sobre esos repositorios. No se importa desde
/// `main.dart`, `lib/app` ni desde otro módulo.
class InMemoryCatalogsStore implements CatalogsStore {
  InMemoryCatalogsStore({bool seed = true}) {
    for (final kind in CatalogKind.values) {
      _entries[kind] = <CatalogEntry>[];
      _entryControllers[kind] =
          StreamController<List<CatalogEntry>>.broadcast();
    }
    if (seed) {
      _seed();
    }
  }

  final Map<CatalogKind, List<CatalogEntry>> _entries = {};
  final Map<CatalogKind, StreamController<List<CatalogEntry>>>
      _entryControllers = {};
  final List<TeachingShiftEntry> _shifts = [];
  final StreamController<List<TeachingShiftEntry>> _shiftController =
      StreamController<List<TeachingShiftEntry>>.broadcast();

  int _sequence = 0;

  @override
  List<CatalogEntry> currentEntries(
    CatalogKind kind, {
    bool includeInactive = false,
  }) {
    return List<CatalogEntry>.unmodifiable(
      _entries[kind]!.where((entry) => includeInactive || entry.isActive),
    );
  }

  @override
  Stream<List<CatalogEntry>> watchEntries(
    CatalogKind kind, {
    bool includeInactive = false,
  }) async* {
    yield currentEntries(kind, includeInactive: includeInactive);
    yield* _entryControllers[kind]!.stream.map(
          (_) => currentEntries(kind, includeInactive: includeInactive),
        );
  }

  @override
  Future<void> saveEntry(CatalogEntry entry) async {
    final list = _entries[entry.kind]!;
    final index = list.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      list.add(entry);
    } else {
      list[index] = entry;
    }
    _entryControllers[entry.kind]!.add(
      currentEntries(entry.kind, includeInactive: true),
    );
  }

  @override
  Future<void> setEntryActive(String id, bool isActive) async {
    for (final kind in CatalogKind.values) {
      final list = _entries[kind]!;
      final index = list.indexWhere((entry) => entry.id == id);
      if (index == -1) {
        continue;
      }
      list[index] = list[index].copyWith(isActive: isActive);
      _entryControllers[kind]!.add(
        currentEntries(kind, includeInactive: true),
      );
      return;
    }
  }

  @override
  List<TeachingShiftEntry> currentShifts({bool includeInactive = false}) {
    return List<TeachingShiftEntry>.unmodifiable(
      _shifts.where((shift) => includeInactive || shift.isActive),
    );
  }

  @override
  Stream<List<TeachingShiftEntry>> watchShifts({
    bool includeInactive = false,
  }) async* {
    yield currentShifts(includeInactive: includeInactive);
    yield* _shiftController.stream.map(
      (_) => currentShifts(includeInactive: includeInactive),
    );
  }

  @override
  Future<void> saveShift(TeachingShiftEntry shift) async {
    final index = _shifts.indexWhere((item) => item.id == shift.id);
    if (index == -1) {
      _shifts.add(shift);
    } else {
      _shifts[index] = shift;
    }
    _shiftController.add(currentShifts(includeInactive: true));
  }

  @override
  Future<void> setShiftActive(String id, bool isActive) async {
    final index = _shifts.indexWhere((shift) => shift.id == id);
    if (index == -1) {
      return;
    }
    _shifts[index] = _shifts[index].copyWith(isActive: isActive);
    _shiftController.add(currentShifts(includeInactive: true));
  }

  /// Libera los controladores de flujo al desmontar la composición.
  Future<void> dispose() async {
    for (final controller in _entryControllers.values) {
      await controller.close();
    }
    await _shiftController.close();
  }

  void _seed() {
    _entries[CatalogKind.subject]!.addAll(const [
      CatalogEntry(
        id: 'subject-demo-1',
        kind: CatalogKind.subject,
        name: 'Matemática',
        code: 'MAT-10',
      ),
      CatalogEntry(
        id: 'subject-demo-2',
        kind: CatalogKind.subject,
        name: 'Física',
        code: 'FIS-11',
      ),
    ]);
    _entries[CatalogKind.group]!.addAll(const [
      CatalogEntry(
        id: 'group-demo-1',
        kind: CatalogKind.group,
        name: '10mo A',
        description: 'Décimo grado, sección A',
      ),
    ]);
    _entries[CatalogKind.activityType]!.addAll(const [
      CatalogEntry(
        id: 'type-demo-1',
        kind: CatalogKind.activityType,
        name: 'Clase',
        description: 'Clase magistral',
      ),
      CatalogEntry(
        id: 'type-demo-2',
        kind: CatalogKind.activityType,
        name: 'Práctica',
      ),
    ]);
    _shifts.addAll(const [
      TeachingShiftEntry(
        id: 'shift-demo-1',
        name: 'Matutino',
        startMinutes: 7 * 60,
        endMinutes: 12 * 60,
        weekdays: {1, 2, 3, 4, 5},
      ),
    ]);
  }
}
