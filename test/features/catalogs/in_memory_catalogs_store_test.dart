import 'package:docentrack/features/catalogs/data/in_memory_catalogs_store.dart';
import 'package:docentrack/features/catalogs/models/catalog_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('saves and deactivates catalog entries', () async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    const entry = CatalogEntry(
      id: 'subject-1',
      kind: CatalogKind.subject,
      name: 'Química',
    );
    await store.saveEntry(entry);
    expect(store.currentEntries(CatalogKind.subject), hasLength(1));

    await store.setEntryActive('subject-1', false);
    expect(store.currentEntries(CatalogKind.subject), isEmpty);
    expect(
      store.currentEntries(CatalogKind.subject, includeInactive: true),
      hasLength(1),
    );
  });

  test('updates an existing catalog entry instead of duplicating it', () async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    const entry = CatalogEntry(
      id: 'group-1',
      kind: CatalogKind.group,
      name: '9no A',
    );
    await store.saveEntry(entry);
    await store.saveEntry(entry.copyWith(name: '9no B'));

    final entries = store.currentEntries(CatalogKind.group);
    expect(entries, hasLength(1));
    expect(entries.single.name, '9no B');
  });

  test('saves shifts and keeps their schedule', () async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    const shift = TeachingShiftEntry(
      id: 'shift-1',
      name: 'Nocturno',
      startMinutes: 18 * 60,
      endMinutes: 22 * 60,
      weekdays: {1, 3, 5},
    );
    await store.saveShift(shift);

    final shifts = store.currentShifts();
    expect(shifts, hasLength(1));
    expect(shifts.single.scheduleLabel, '18:00 – 22:00');
    expect(shifts.single.weekdaysLabel, 'L X V');
  });

  test('deactivates a shift without deleting it', () async {
    final store = InMemoryCatalogsStore();
    addTearDown(store.dispose);

    await store.setShiftActive('shift-demo-1', false);

    expect(store.currentShifts(), isEmpty);
    expect(store.currentShifts(includeInactive: true), hasLength(1));
  });

  test('watchEntries emits the current list and later changes', () async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    final emissions = <List<CatalogEntry>>[];
    final subscription = store
        .watchEntries(CatalogKind.subject, includeInactive: true)
        .listen(emissions.add);
    addTearDown(subscription.cancel);

    await Future<void>.delayed(Duration.zero);
    expect(emissions, hasLength(1));
    expect(emissions.single, isEmpty);

    const entry = CatalogEntry(
      id: 'subject-stream',
      kind: CatalogKind.subject,
      name: 'Arte',
    );
    await store.saveEntry(entry);
    await Future<void>.delayed(Duration.zero);

    expect(emissions, hasLength(2));
    expect(emissions.last.single, entry);
  });

  test('watchShifts emits the current list and later changes', () async {
    final store = InMemoryCatalogsStore(seed: false);
    addTearDown(store.dispose);

    final emissions = <List<TeachingShiftEntry>>[];
    final subscription = store
        .watchShifts(includeInactive: true)
        .listen(emissions.add);
    addTearDown(subscription.cancel);

    await Future<void>.delayed(Duration.zero);
    expect(emissions.single, isEmpty);

    const shift = TeachingShiftEntry(
      id: 'shift-stream',
      name: 'Matutino',
      startMinutes: 7 * 60,
      endMinutes: 12 * 60,
      weekdays: {1, 2, 3, 4, 5},
    );
    await store.saveShift(shift);
    await Future<void>.delayed(Duration.zero);

    expect(emissions, hasLength(2));
    expect(emissions.last.single.name, 'Matutino');
  });
}
