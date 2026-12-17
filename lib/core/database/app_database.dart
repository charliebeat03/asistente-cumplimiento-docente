import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'schema.dart';

/// SQLite local administrado por Drift.
///
/// El esquema y las migraciones se ejecutan en el callback `setup` de
/// NativeDatabase, antes de que Drift empiece a procesar consultas. Se usa
/// DatabaseConnection con SQL explícito para no requerir código generado.
class AppDatabase {
  AppDatabase._(this.connection);

  final DatabaseConnection connection;

  static const schemaVersion = 1;
  Future<void> _transactionTail = Future<void>.value();

  static Future<AppDatabase> open() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'docentrack.sqlite'));
    return openAt(file);
  }

  /// Abre una base en una ruta concreta. Útil para pruebas de reinicio y
  /// escenarios de almacenamiento controlado.
  static Future<AppDatabase> openAt(File file) async {
    await file.parent.create(recursive: true);
    final executor = NativeDatabase.createInBackground(
      file,
      setup: _setupSqliteDatabase,
    );
    final database = AppDatabase._(DatabaseConnection(executor));
    await database.initialize();
    return database;
  }

  /// Constructor para pruebas aisladas. No persiste en disco.
  static Future<AppDatabase> inMemory() async {
    final database = AppDatabase._(
      DatabaseConnection(
        NativeDatabase.memory(setup: _setupSqliteDatabase),
      ),
    );
    await database.initialize();
    return database;
  }

  /// Fuerza la apertura. NativeDatabase ejecuta el callback setup primero;
  /// QueryExecutorUser permite a Drift completar el ciclo de apertura.
  Future<void> initialize() async {
    await connection.executor.ensureOpen(_DatabaseOpenUser());
  }

  Future<T> transaction<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _transactionTail = _transactionTail.then((_) async {
      try {
        await connection.runCustom('BEGIN IMMEDIATE');
        try {
          final result = await action();
          await connection.runCustom('COMMIT');
          completer.complete(result);
        } catch (error, stackTrace) {
          await connection.runCustom('ROLLBACK');
          completer.completeError(error, stackTrace);
        }
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<void> close() async {
    await _transactionTail;
    await connection.close();
  }
}

/// Callback de SQLite ejecutado antes de que Drift use la conexión.
///
/// Debe permanecer como función top-level porque NativeDatabase puede
/// ejecutarlo en su isolate de base de datos.
void _setupSqliteDatabase(dynamic database) {
  database.execute('PRAGMA foreign_keys = ON');

  final rows = database.select('PRAGMA user_version');
  final currentVersion = (rows.first['user_version'] as int?) ?? 0;
  if (currentVersion > AppDatabase.schemaVersion) {
    throw StateError(
      'La base de datos usa una versión más reciente '
      '($currentVersion) que esta aplicación (${AppDatabase.schemaVersion}).',
    );
  }
  if (currentVersion == AppDatabase.schemaVersion) return;

  database.execute('BEGIN IMMEDIATE');
  try {
    if (currentVersion < 1) {
      for (final statement in initialSchema) {
        database.execute(statement);
      }
    }
    database.execute('PRAGMA user_version = ${AppDatabase.schemaVersion}');
    database.execute('COMMIT');
  } catch (_) {
    database.execute('ROLLBACK');
    rethrow;
  }
}


class _DatabaseOpenUser extends QueryExecutorUser {
  @override
  int get schemaVersion => AppDatabase.schemaVersion;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}
