import 'dart:async';

import '../../../data/models/catalog_models.dart' as data;
import '../../../data/repositories/catalog_repository.dart';
import '../models/catalog_models.dart';
import 'catalogs_store.dart';

/// Adaptador entre la interfaz de Nelson y los repositorios SQLite de Iván.
/// La pantalla solo conoce CatalogsStore; la fuente de verdad es SQLite.
class SqliteCatalogsStore implements CatalogsStore {
  SqliteCatalogsStore({
    required SubjectRepository subjects,
    required GroupRepository groups,
    required ActivityTypeRepository activityTypes,
    required TeachingShiftRepository shifts,
  })  : _subjects = subjects,
        _groups = groups,
        _activityTypes = activityTypes,
        _shifts = shifts {
    _subscriptions.add(
      _subjects.watchAll(includeInactive: true).listen((rows) {
        _subjectCache = rows;
      }),
    );
    _subscriptions.add(
      _groups.watchAll(includeInactive: true).listen((rows) {
        _groupCache = rows;
      }),
    );
    _subscriptions.add(
      _activityTypes.watchAll(includeInactive: true).listen((rows) {
        _typeCache = rows;
      }),
    );
    _subscriptions.add(
      _shifts.watchAll(includeInactive: true).listen((rows) {
        _shiftCache = rows;
      }),
    );
  }

  final SubjectRepository _subjects;
  final GroupRepository _groups;
  final ActivityTypeRepository _activityTypes;
  final TeachingShiftRepository _shifts;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  List<data.Subject> _subjectCache = [];
  List<data.StudentGroup> _groupCache = [];
  List<data.ActivityType> _typeCache = [];
  List<data.TeachingShift> _shiftCache = [];

  @override
  List<CatalogEntry> currentEntries(
    CatalogKind kind, {
    bool includeInactive = false,
  }) {
    final rows = switch (kind) {
      CatalogKind.subject => _subjectCache.map(
          (item) => CatalogEntry(
            id: item.id,
            kind: kind,
            name: item.name,
            code: item.code,
            isActive: item.isActive,
          ),
        ),
      CatalogKind.group => _groupCache.map(
          (item) => CatalogEntry(
            id: item.id,
            kind: kind,
            name: item.name,
            description: item.description,
            isActive: item.isActive,
          ),
        ),
      CatalogKind.activityType => _typeCache.map(
          (item) => CatalogEntry(
            id: item.id,
            kind: kind,
            name: item.name,
            description: item.description,
            isActive: item.isActive,
          ),
        ),
    };
    return List.unmodifiable(
      rows.where((item) => includeInactive || item.isActive),
    );
  }

  @override
  Stream<List<CatalogEntry>> watchEntries(
    CatalogKind kind, {
    bool includeInactive = false,
  }) {
    final source = switch (kind) {
      CatalogKind.subject => _subjects.watchAll(includeInactive: true).map(
            (rows) => rows
                .map(
                  (item) => CatalogEntry(
                    id: item.id,
                    kind: kind,
                    name: item.name,
                    code: item.code,
                    isActive: item.isActive,
                  ),
                )
                .toList(growable: false),
          ),
      CatalogKind.group => _groups.watchAll(includeInactive: true).map(
            (rows) => rows
                .map(
                  (item) => CatalogEntry(
                    id: item.id,
                    kind: kind,
                    name: item.name,
                    description: item.description,
                    isActive: item.isActive,
                  ),
                )
                .toList(growable: false),
          ),
      CatalogKind.activityType =>
        _activityTypes.watchAll(includeInactive: true).map(
              (rows) => rows
                  .map(
                    (item) => CatalogEntry(
                      id: item.id,
                      kind: kind,
                      name: item.name,
                      description: item.description,
                      isActive: item.isActive,
                    ),
                  )
                  .toList(growable: false),
            ),
    };
    return source.map(
      (rows) => List.unmodifiable(
        rows.where((item) => includeInactive || item.isActive),
      ),
    );
  }

  @override
  Future<void> saveEntry(CatalogEntry entry) async {
    switch (entry.kind) {
      case CatalogKind.subject:
        await _subjects.save(
          data.Subject(
            id: entry.id,
            name: entry.name,
            code: entry.code,
            isActive: entry.isActive,
          ),
        );
        break;
      case CatalogKind.group:
        await _groups.save(
          data.StudentGroup(
            id: entry.id,
            name: entry.name,
            description: entry.description,
            isActive: entry.isActive,
          ),
        );
        break;
      case CatalogKind.activityType:
        await _activityTypes.save(
          data.ActivityType(
            id: entry.id,
            name: entry.name,
            description: entry.description,
            isActive: entry.isActive,
          ),
        );
        break;
    }
  }

  @override
  Future<void> setEntryActive(String id, bool isActive) async {
    if (await _subjects.getById(id) != null) {
      await _subjects.setActive(id, isActive);
      return;
    }
    if (await _groups.getById(id) != null) {
      await _groups.setActive(id, isActive);
      return;
    }
    if (await _activityTypes.getById(id) != null) {
      await _activityTypes.setActive(id, isActive);
      return;
    }
    throw StateError('No existe el registro de catálogo $id.');
  }

  @override
  List<TeachingShiftEntry> currentShifts({
    bool includeInactive = false,
  }) =>
      List.unmodifiable(
        _shiftCache.where((item) => includeInactive || item.isActive).map(
              (item) => TeachingShiftEntry(
                id: item.id,
                name: item.name,
                startMinutes: item.startMinutes,
                endMinutes: item.endMinutes,
                weekdays: item.weekdays,
                isActive: item.isActive,
              ),
            ),
      );

  @override
  Stream<List<TeachingShiftEntry>> watchShifts({
    bool includeInactive = false,
  }) =>
      _shifts.watchAll(includeInactive: true).map(
            (rows) => List.unmodifiable(
              rows.where((item) => includeInactive || item.isActive).map(
                    (item) => TeachingShiftEntry(
                      id: item.id,
                      name: item.name,
                      startMinutes: item.startMinutes,
                      endMinutes: item.endMinutes,
                      weekdays: item.weekdays,
                      isActive: item.isActive,
                    ),
                  ),
            ),
          );

  @override
  Future<void> saveShift(TeachingShiftEntry shift) => _shifts.save(
        data.TeachingShift(
          id: shift.id,
          name: shift.name,
          startMinutes: shift.startMinutes,
          endMinutes: shift.endMinutes,
          weekdays: shift.weekdays,
          isActive: shift.isActive,
        ),
      );

  @override
  Future<void> setShiftActive(String id, bool isActive) =>
      _shifts.setActive(id, isActive);

  /// Refresca los flujos después de restaurar datos directamente en SQLite.
  void refreshAfterExternalImport() {
    (_subjects as LocalSubjectRepository).notifyChanged();
    (_groups as LocalGroupRepository).notifyChanged();
    (_activityTypes as LocalActivityTypeRepository).notifyChanged();
    (_shifts as LocalTeachingShiftRepository).notifyChanged();
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }
}
