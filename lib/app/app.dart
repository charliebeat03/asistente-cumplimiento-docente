import 'package:flutter/material.dart';

import '../core/database/app_database.dart';
import '../data/repositories/catalog_repository.dart';
import '../data/repositories/teaching_activity_repository.dart';
import '../features/catalogs/catalogs_page.dart';
import '../features/catalogs/data/sqlite_catalogs_store.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/schedule/schedule_page.dart';
import 'app_shell.dart';
import 'app_theme.dart';
import 'module_placeholder.dart';

/// Punto único de composición: una base SQLite y repositorios compartidos.
class DocenTrackApp extends StatefulWidget {
  const DocenTrackApp({super.key});

  @override
  State<DocenTrackApp> createState() => _DocenTrackAppState();
}

class _DocenTrackAppState extends State<DocenTrackApp>
    with WidgetsBindingObserver {
  late Future<_AppServices> _servicesFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _servicesFuture = _openServices();
  }

  Future<_AppServices> _openServices() async {
    final database = await AppDatabase.open();
    final subjects = LocalSubjectRepository(database);
    final groups = LocalGroupRepository(database);
    final types = LocalActivityTypeRepository(database);
    final shifts = LocalTeachingShiftRepository(database);
    final activities = LocalTeachingActivityRepository(database);
    final catalogs = SqliteCatalogsStore(
      subjects: subjects,
      groups: groups,
      activityTypes: types,
      shifts: shifts,
    );
    await activities.refreshExpiredUnconfirmed();
    return _AppServices(
      database: database,
      activities: activities,
      catalogs: catalogs,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _servicesFuture.then((services) {
        services.activities.refreshExpiredUnconfirmed();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _servicesFuture.then((services) async {
      await services.catalogs.dispose();
      await services.activities.dispose();
      await services.database.close();
    }, onError: (_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_AppServices>(
      future: _servicesFuture,
      builder: (context, snapshot) {
        return MaterialApp(
          title: 'DocenTrack',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: snapshot.hasError
              ? _StartupError(onRetry: () {
                  setState(() => _servicesFuture = _openServices());
                })
              : !snapshot.hasData
                  ? const _StartupLoading()
                  : _buildShell(snapshot.data!),
        );
      },
    );
  }

  Widget _buildShell(_AppServices services) => AppShell(
        pages: [
          DashboardPage(repository: services.activities),
          SchedulePage(repository: services.activities),
          CatalogsPage(store: services.catalogs),
          const ModulePlaceholder(
            icon: Icons.history,
            title: 'Historial',
            description:
                'Consulta el historial de declaraciones y cambios de estado.',
          ),
        ],
      );
}

class _AppServices {
  const _AppServices({
    required this.database,
    required this.activities,
    required this.catalogs,
  });

  final AppDatabase database;
  final LocalTeachingActivityRepository activities;
  final SqliteCatalogsStore catalogs;
}

class _StartupLoading extends StatelessWidget {
  const _StartupLoading();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Preparando DocenTrack…'),
            ],
          ),
        ),
      );
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.storage_rounded, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'No se pudo abrir la base de datos local.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
}
