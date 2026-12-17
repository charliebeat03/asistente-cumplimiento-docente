import 'package:flutter/material.dart';

import '../core/database/app_database.dart';
import '../core/domain/activity_status.dart';
import '../data/repositories/catalog_repository.dart';
import '../data/repositories/teaching_activity_repository.dart';
import '../features/catalogs/catalogs_page.dart';
import '../features/catalogs/data/sqlite_catalogs_store.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/history/history_page.dart';
import '../features/notifications/local_notification_service.dart';
import '../features/schedule/schedule_page.dart';
import '../features/statistics/statistics_page.dart';
import 'app_shell.dart';
import 'app_theme.dart';
import 'docentrack_mark.dart';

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
    final notifications = LocalNotificationService();
    await notifications.initialize();
    final catalogs = SqliteCatalogsStore(
      subjects: subjects,
      groups: groups,
      activityTypes: types,
      shifts: shifts,
    );
    await activities.refreshExpiredUnconfirmed();
    final existing =
        await activities.watchRange(DateTime(2000), DateTime(2100)).first;
    for (final activity in existing) {
      if (activity.status != ActivityStatus.completedOnTime &&
          activity.status != ActivityStatus.completedLate &&
          activity.status != ActivityStatus.notExecuted &&
          activity.status != ActivityStatus.cancelled) {
        await notifications.scheduleActivityReminder(activity);
      }
    }
    return _AppServices(
      database: database,
      activities: activities,
      catalogs: catalogs,
      notifications: notifications,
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
  Widget build(BuildContext context) => FutureBuilder<_AppServices>(
        future: _servicesFuture,
        builder: (context, snapshot) => MaterialApp(
          title: 'DocenTrack',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: snapshot.hasError
              ? _StartupError(
                  onRetry: () =>
                      setState(() => _servicesFuture = _openServices()),
                )
              : !snapshot.hasData
                  ? const _StartupLoading()
                  : _buildShell(snapshot.data!),
        ),
      );

  Widget _buildShell(_AppServices services) => AppShell(
        pages: [
          DashboardPage(
            repository: services.activities,
            catalogs: services.catalogs,
            notifications: services.notifications,
          ),
          SchedulePage(
            repository: services.activities,
            catalogs: services.catalogs,
            notifications: services.notifications,
          ),
          CatalogsPage(store: services.catalogs),
          StatisticsPage(repository: services.activities),
          HistoryPage(
            repository: services.activities,
            database: services.database,
            onImportComplete: () {
              services.activities.notifyExternalChanges();
              services.catalogs.refreshAfterExternalImport();
            },
          ),
        ],
      );
}

class _AppServices {
  const _AppServices({
    required this.database,
    required this.activities,
    required this.catalogs,
    required this.notifications,
  });

  final AppDatabase database;
  final LocalTeachingActivityRepository activities;
  final SqliteCatalogsStore catalogs;
  final LocalNotificationService notifications;
}

class _StartupLoading extends StatelessWidget {
  const _StartupLoading();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF102B55), Color(0xFF071A3E)],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const DocenTrackMark(size: 112),
                const SizedBox(height: 24),
                const Text(
                  'DocenTrack',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .3,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Asistente para el cumplimiento docente',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFD5E7FA), fontSize: 14),
                ),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF20E3C2),
                  ),
                ),
              ],
            ),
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
                const DocenTrackMark(size: 72),
                const SizedBox(height: 20),
                const Icon(Icons.storage_rounded, size: 32),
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
