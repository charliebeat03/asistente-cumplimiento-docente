import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'schema.dart';

/// SQLite local administrado por Drift.
///
/// Se usa DatabaseConnection con SQL explícito para mantener el esquema y las
/// migraciones visibles y evitar código generado durante esta primera versión.
/// Los repositorios no deben acceder directamente al executor.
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
    final executor = NativeDatabase.createInBackground(file);
    final database = AppDatabase._(DatabaseConnection(executor));
    await database.initialize();
    return database;
  }

  /// Constructor para pruebas aisladas. No persiste en disco.
  static Future<AppDatabase> inMemory() async {
    final database = AppDatabase._(
      DatabaseConnection(NativeDatabase.memory()),
    );
    await database.initialize();
    return database;
  }

  Future<void> initialize() async {
    // Drift abre el ejecutor antes de permitir SQL. Las migraciones se ejecutan
    // desde QueryExecutorUser.beforeOpen, que es el hook oficial de apertura.
    await connection.executor.ensureOpen(_AppDatabaseExecutorUser());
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


class _AppDatabaseExecutorUser extends QueryExecutorUser {
  @override
  int get schemaVersion => AppDatabase.schemaVersion;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {
    await executor.runCustom('PRAGMA foreign_keys = ON');
    final currentVersion = details.versionBefore ?? 0;
    if (currentVersion > AppDatabase.schemaVersion) {
      throw StateError(
        'La base de datos usa una versión más reciente '
        '($currentVersion) que esta aplicación (${AppDatabase.schemaVersion}).',
      );
    }

    if (currentVersion < 1) {
      await executor.runCustom('BEGIN IMMEDIATE');
      try {
        for (final statement in initialSchema) {
          await executor.runCustom(statement);
        }
        await executor.runCustom(
          'PRAGMA user_version = ${AppDatabase.schemaVersion}',
        );
        await executor.runCustom('COMMIT');
      } catch (_) {
        await executor.runCustom('ROLLBACK');
        rethrow;
      }
    }
  }
}
