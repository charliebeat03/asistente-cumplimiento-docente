# Implementación de persistencia

## Apertura
Crear una instancia única de `AppDatabase` al componer la aplicación:

```dart
final database = await AppDatabase.open();
final subjects = LocalSubjectRepository(database);
final groups = LocalGroupRepository(database);
final activityTypes = LocalActivityTypeRepository(database);
final shifts = LocalTeachingShiftRepository(database);
final activities = LocalTeachingActivityRepository(database);
```

La composición raíz pertenece a Carlos; no se debe abrir una base de datos
nueva por pantalla.

## Ciclo de vida
Mantener la instancia de `AppDatabase` durante la vida de la aplicación.
Cerrar repositorios (sus streams) y finalmente la base al desmontar la
composición. No cerrar la base al navegar entre pantallas.

## Catálogos
Guardar con IDs estables y desactivar mediante `setActive`. La desactivación
no elimina registros ni rompe relaciones históricas. Los streams de cada
repositorio emiten una consulta inicial y vuelven a consultar tras las
escrituras realizadas por esa instancia.

## Actividades y evidencias
Crear una actividad con referencias a catálogos existentes. Para confirmar,
invocar `recordConfirmation` con fecha/hora real, coordenadas, precisión y
ruta local opcional de foto. El repositorio clasifica la confirmación y guarda
evidencia + estado + evento de historial en una transacción. Una actividad ya
confirmada, cancelada o con resultado definitivo no admite una nueva
confirmación (`StateError`).

El historial se consulta con `watchHistory(activityId)` y las evidencias
con `getEvidence(activityId)`.

El proceso de vencimiento debe invocar
`refreshExpiredUnconfirmed(now: DateTime.now())` al iniciar/reanudar la app
y antes de presentar estados derivados. La falta de evidencia produce
«Sin confirmar en plazo», no «No ejecutada».

## Verificación
```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
```

Las pruebas añadidas cubren esquema, claves foráneas, catálogos, turnos,
confirmación en el límite, confirmación tardía, vencimiento y rollback de una
confirmación fallida. Hasta que CI las ejecute, deben considerarse escritas,
no verificadas.
