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
    final database = AppDatabase._(DatabaseConnection.fromExecutor(executor));
    await database.initialize();
    return database;
  }

  /// Constructor para pruebas aisladas. No persiste en disco.
  static Future<AppDatabase> inMemory() async {
    final database = AppDatabase._(
      DatabaseConnection.fromExecutor(NativeDatabase.memory()),
    );
    await database.initialize();
    return database;
  }

  Future<void> initialize() async {
    await connection.runCustom('PRAGMA foreign_keys = ON');
    final rows = await connection.runSelect('PRAGMA user_version', const []);
    final currentVersion = (rows.first['user_version'] as int?) ?? 0;
    if (currentVersion > schemaVersion) {
      throw StateError(
        'La base de datos usa una versión más reciente '
        '($currentVersion) que esta aplicación ($schemaVersion).',
      );
    }
    if (currentVersion == schemaVersion) return;

    await connection.runCustom('BEGIN IMMEDIATE');
    try {
      if (currentVersion < 1) {
        for (final statement in initialSchema) {
          await connection.runCustom(statement);
        }
      }
      await connection.runCustom('PRAGMA user_version = $schemaVersion');
      await connection.runCustom('COMMIT');
    } catch (_) {
      await connection.runCustom('ROLLBACK');
      rethrow;
    }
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

  Future<void> close() async {\n    await _transactionTail;\n    await connection.close();\n  }
}
