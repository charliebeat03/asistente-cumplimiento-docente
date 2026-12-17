import '../models/catalog_models.dart';

/// Puerto de datos que necesita el módulo de catálogos.
///
/// Es una abstracción pequeña y deliberadamente independiente de SQLite/Drift.
/// La implementación definitiva vivirá en `lib/data` (Iván) y se conectará por
/// un adaptador en la composición de la aplicación (Carlos). Así las pantallas
/// no conocen la base de datos ni se duplican entidades ni repositorios.
abstract interface class CatalogsStore {
  /// Valor actual, útil como `initialData` de un `StreamBuilder`.
  List<CatalogEntry> currentEntries(
    CatalogKind kind, {
    bool includeInactive = false,
  });

  /// Flujo reactivo de entradas del catálogo indicado.
  Stream<List<CatalogEntry>> watchEntries(
    CatalogKind kind, {
    bool includeInactive = false,
  });

  /// Crea o actualiza una entrada. La desactivación se hace con
  /// [setEntryActive] para no borrar datos de referencia en uso.
  Future<void> saveEntry(CatalogEntry entry);

  Future<void> setEntryActive(String id, bool isActive);

  List<TeachingShiftEntry> currentShifts({bool includeInactive = false});

  Stream<List<TeachingShiftEntry>> watchShifts({
    bool includeInactive = false,
  });

  Future<void> saveShift(TeachingShiftEntry shift);

  Future<void> setShiftActive(String id, bool isActive);
}
