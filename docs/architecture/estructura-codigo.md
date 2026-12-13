# Estructura inicial del código

## Mapa de módulos
```text
lib/
  app/                    # Carlos: raíz, tema y navegación
  core/
    domain/               # Carlos: reglas puras
    database/             # Iván
    notifications/        # Carlos inicialmente
    location/             # Carlos inicialmente
  data/                   # Iván: modelos, repositorios y datasources
  features/
    dashboard/            # Jorge
    schedule/             # Jorge
    catalogs/             # Nelson
    activities/           # Carlos inicialmente
    evidence/             # Carlos inicialmente
    history/              # Carlos inicialmente
    statistics/           # Carlos inicialmente
  main.dart
test/
docs/
```

## Reglas de dependencia
- app compone dependencias y navegación.
- features dependen de abstracciones/casos de uso, no de Drift.
- data implementa repositorios y fuentes de datos.
- core/domain contiene reglas puras sin Flutter ni SQLite.
- No importar widgets de una feature desde otra.
- Los widgets no calculan plazos ni ejecutan SQL.
- pubspec, main.dart, app, rutas y configuración Android requieren coordinación con Carlos.
