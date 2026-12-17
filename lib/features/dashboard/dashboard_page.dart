import 'package:flutter/material.dart';

import '../../app/docentrack_mark.dart';
import '../../core/domain/activity_status.dart';
import '../../data/models/activity_models.dart';
import '../../data/repositories/teaching_activity_repository.dart';
import '../activity/activity_form_page.dart';
import '../catalogs/data/catalogs_store.dart';
import '../notifications/local_notification_service.dart';

/// Resumen construido exclusivamente con las actividades persistidas en SQLite.
class DashboardPage extends StatelessWidget {
  const DashboardPage(
      {super.key,
      required this.repository,
      this.catalogs,
      required this.notifications});

  final TeachingActivityRepository repository;
  final CatalogsStore? catalogs;
  final LocalNotificationService notifications;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day);
    final to = from.add(const Duration(days: 1));
    return Scaffold(
      appBar: docenTrackAppBar('Resumen docente'),
      floatingActionButton: catalogs == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ActivityFormPage(
                    repository: repository,
                    catalogs: catalogs!,
                    notifications: notifications,
                  ),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Nueva actividad'),
            ),
      body: StreamBuilder<List<TeachingActivity>>(
        stream: repository.watchRange(from, to),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('No se pudo cargar el resumen.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final activities = snapshot.data!;
          final scheduled = activities
              .where((a) =>
                  a.status == ActivityStatus.scheduled ||
                  a.status == ActivityStatus.upcoming)
              .length;
          final completed = activities
              .where((a) =>
                  a.status == ActivityStatus.completedOnTime ||
                  a.status == ActivityStatus.completedLate)
              .length;
          final inProgress = activities
              .where((a) => a.status == ActivityStatus.inProgress)
              .length;
          final awaiting = activities
              .where(
                  (a) => a.status == ActivityStatus.awaitingOnTimeConfirmation)
              .length;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                now.hour < 12 ? '¡Buenos días!' : '¡Bienvenido!',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text('Resumen de ' + _dateLabel(now)),
              const SizedBox(height: 18),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month, size: 32),
                  title: Text(
                    activities.length.toString() + ' actividades hoy',
                  ),
                  subtitle: const Text('Datos guardados localmente'),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tu cumplimiento',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.8,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  _MetricCard(title: 'Programadas', count: scheduled),
                  _MetricCard(title: 'Ejecutadas', count: completed),
                  _MetricCard(title: 'En curso', count: inProgress),
                  _MetricCard(title: 'Sin confirmar', count: awaiting),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Actividades de hoy',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (activities.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No hay actividades registradas para hoy.',
                    ),
                  ),
                )
              else
                for (final activity in activities)
                  _ActivityTile(activity: activity),
            ],
          );
        },
      ),
    );
  }

  static String _dateLabel(DateTime date) =>
      date.day.toString().padLeft(2, '0') +
      '/' +
      date.month.toString().padLeft(2, '0') +
      '/' +
      date.year.toString();
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                count.toString(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(title),
            ],
          ),
        ),
      );
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});

  final TeachingActivity activity;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(Icons.event_note_outlined),
          title: Text('Actividad · ' + activity.subjectId),
          subtitle: Text(
            _timeLabel(activity.plannedStart) + ' · Grupo ' + activity.groupId,
          ),
          trailing: Text(
            activity.status.label,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
      );

  static String _timeLabel(DateTime date) =>
      date.hour.toString().padLeft(2, '0') +
      ':' +
      date.minute.toString().padLeft(2, '0');
}
