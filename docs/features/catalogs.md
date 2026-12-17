# Módulo de catálogos

**Responsable:** Nelson Guillermo. **Rama:** `feat/nelson-catalogs`.
**Área de propiedad:** `lib/features/catalogs/**` y sus pruebas.

## 1. Objetivo
Administrar los datos de referencia que el profesor necesita para registrar
afectaciones: **asignaturas**, **grupos**, **tipos de actividad** y **turnos
configurables**. El módulo cubre crear, listar, editar y desactivar/activar,
con validación y estados vacío/error.

## 2. Alcance y límites
- No se crean tablas, DAOs ni repositorios SQLite/Drift.
- No se modifica `main.dart`, `lib/app/**`, `lib/core/database/**` ni
  `lib/data/**`.
- No se inventan campos: se usan los del contrato
  `docs/database/contratos-repositorios.md`.
- La fotografía, GPS y notificaciones no pertenecen a este módulo.

## 3. Estructura
```text
lib/features/catalogs/
  catalogs_page.dart              # Pantalla con 4 pestañas
  models/catalog_models.dart      # Modelos de presentación
  validation/catalog_validators.dart
  data/catalogs_store.dart        # Puerto (abstracción) de datos
  data/in_memory_catalogs_store.dart  # Fixtures TEMPORALES
  widgets/catalog_entry_form.dart
  widgets/teaching_shift_form.dart
  widgets/catalog_states.dart
```

## 4. Contrato consumido por la UI
La interfaz depende solo de `CatalogsStore`, no de Drift:

```dart
abstract interface class CatalogsStore {
  List<CatalogEntry> currentEntries(CatalogKind kind,
      {bool includeInactive = false});
  Stream<List<CatalogEntry>> watchEntries(CatalogKind kind,
      {bool includeInactive = false});
  Future<void> saveEntry(CatalogEntry entry);
  Future<void> setEntryActive(String id, bool isActive);

  List<TeachingShiftEntry> currentShifts({bool includeInactive = false});
  Stream<List<TeachingShiftEntry>> watchShifts({bool includeInactive = false});
  Future<void> saveShift(TeachingShiftEntry shift);
  Future<void> setShiftActive(String id, bool isActive);
}
```

### 4.1 Fixtures temporales (no es solución final)
`InMemoryCatalogsStore` existe **solo** porque
`docs/teamwork/inicio-modulos.md` y `docs/project-state.md` permiten fixtures
iniciales mientras Iván publica la persistencia. **No se importa desde
`main.dart` ni desde `lib/app`.** Debe sustituirse por un adaptador sobre los
repositorios reales.

## 5. Propuesta de contrato para Iván (pendiente de aprobación)
La propuesta ya documentada en `docs/database/contratos-repositorios.md`
(`SubjectRepository`, `GroupRepository`, `ActivityTypeRepository`,
`TeachingShiftRepository`) es suficiente. Nelson solicita:

1. Confirmar los tipos definitivos de `Subject`, `StudentGroup`,
   `ActivityType` y `TeachingShift` en `lib/data/models`.
2. Confirmar la estrategia de IDs (los fixtures usan `local-<timestamp>`; los
   reales deben generarse en la capa de datos, no en la UI).
3. Exponer `watchAll({bool includeInactive})`, `save(...)` y
   `setActive(id, bool)` como ya propone el contrato.

**Mapeo previsto** (lo implementará Carlos en la composición, sin tocar la UI):

| UI (`features/catalogs`) | Persistencia (`lib/data`, Iván) |
|---|---|
| `CatalogKind.subject` | `Subject` |
| `CatalogKind.group` | `StudentGroup` |
| `CatalogKind.activityType` | `ActivityType` |
| `TeachingShiftEntry` | `TeachingShift` |
| `includeInactive` | mismo parámetro del contrato |

## 6. Campos y validaciones
| Campo | Regla |
|---|---|
| Nombre | Obligatorio, ≤ 80 caracteres, sin espacios vacíos. |
| Código (asignaturas) | Opcional, ≤ 20, solo letras/números/`.`/`-`/`_`. |
| Descripción (grupos y tipos) | Opcional, ≤ 200. |
| Hora de inicio/fin (turnos) | Ambas obligatorias; fin posterior a inicio. |
| Días (turnos) | Al menos uno; convención `DateTime` (1 = lunes). |

Los turnos son configurables: no hay horarios fijos en el código.

## 7. Pruebas escritas (NO ejecutadas aquí)
- `test/features/catalogs/catalog_validators_test.dart`: nombre, código,
  descripción, rango horario, días y conversión de horas (14 casos).
- `test/features/catalogs/in_memory_catalogs_store_test.dart`: crear,
  actualizar sin duplicar, desactivar entradas y turnos, y emisiones de los
  flujos `watchEntries`/`watchShifts` (6 casos).
- `test/features/catalogs/catalogs_page_test.dart`: pestañas, estados vacíos,
  creación de asignatura/grupo/tipo de actividad, edición de asignatura y de
  turno, validación de horas y días, desactivación con confirmación y
  reactivación (11 casos).

**Estado real:** verificado en GitHub Actions (Flutter 3.50.3 / Dart 3.14.3) en
el PR #6: `dart format` sin cambios, `flutter analyze` correcto y 39 pruebas del
repositorio en verde (31 de este módulo). El entorno del equipo de edición no
tiene Flutter/Dart, así que no hay ejecución local.

### 7.1 Decisiones de interfaz
- Desactivar pide confirmación (no borra el dato, solo lo oculta de los
  listados activos). Reactivar no pide confirmación.
- Mientras el flujo no emite, se muestra `CatalogLoadingState`; si falla, se
  muestra `CatalogErrorState` con botón «Reintentar» que reabre el flujo.
- Las tarjetas exponen el menú de acciones con etiqueta de accesibilidad
  («Acciones de …»).

### 7.2 Convenciones que afectan a este módulo
- **Formato:** `pubspec.yaml` declara `sdk: ">=3.3.0 <4.0.0"`, así que
  `dart format` usa el estilo *short* (versión de lenguaje 3.3, anterior a 3.7).
  No reindentar a mano con el estilo *tall*: el CI lo rechaza.
- **Pruebas de widgets:** no depender de tooltips ni textos del framework en
  inglés. Para el selector de hora se usa `find.byIcon(Icons.keyboard_outlined)`,
  que no cambia con la localización.
- **`BuildContext` tras `await`:** comprobar `mounted` antes de volver a usar el
  contexto (patrón aplicado en `CatalogsPage`).

## 8. Integración pendiente (Carlos)
1. Implementar un adaptador de `CatalogsStore` sobre los repositorios de Iván.
2. Inyectar `CatalogsPage(store: adaptador)` en la navegación raíz.
3. Revisar e integrar el PR #6.

## 9. Limitaciones conocidas
- La fuente de datos es temporal y en memoria.
- APK release construido en CI; aún no instalado ni probado en dispositivo.
- La navegación raíz está actualmente ausente en `main` (ver bitácora), por lo
  que esta pantalla aún no es alcanzable desde la app.
- No se valida duplicidad de nombres: no está en el contrato aprobado; requiere
  decisión de Carlos/Iván antes de implementarlo.
- Los IDs `local-<timestamp>` son provisionales y deben generarse en la capa de
  datos cuando exista la persistencia real.


## 8. Integración real en la aplicación
- El PR #6 original se cerró sin fusión directa porque su rama había divergido de `main`. El módulo de catálogos fue incorporado a la rama de integración final y fusionado mediante PR #8.
- La pantalla de producción recibe `SqliteCatalogsStore`, que adapta `SubjectRepository`, `GroupRepository`, `ActivityTypeRepository` y `TeachingShiftRepository`.
- `InMemoryCatalogsStore` queda como implementación de apoyo/pruebas; no es la fuente de datos de producción.
- La composición de `DocenTrackApp` comparte una única instancia de `AppDatabase` entre catálogos y actividades.
- Las pruebas del módulo se ejecutaron como parte del workflow de integración #49972653710 y pasaron.
