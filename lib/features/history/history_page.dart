import 'package:flutter/material.dart';

import '../../app/docentrack_mark.dart';
import '../../core/domain/activity_status.dart';
import '../../data/models/activity_models.dart';
import '../../core/database/app_database.dart';
import '../../data/repositories/teaching_activity_repository.dart';
import '../data_transfer/data_transfer_page.dart';

/// Historial local de actividades y cambios de estado.
class HistoryPage extends StatelessWidget {
  const HistoryPage({
    super.key,
    required this.repository,
    required this.database,
    required this.onImportComplete,
  });

  final TeachingActivityRepository repository;
  final AppDatabase database;
  final VoidCallback onImportComplete;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: docenTrackAppBar(
          'Historial',
          actions: [
            IconButton(
              tooltip: 'Copias de seguridad',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DataTransferPage(
                    database: database,
                    onImported: onImportComplete,
                  ),
                ),
              ),
              icon: const Icon(Icons.backup_outlined),
            ),
          ],
        ),
        body: StreamBuilder<List<TeachingActivity>>(
          stream: repository.watchRange(
            DateTime(2000),
            DateTime(2100),
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('No se pudo cargar el historial.'),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final activities = snapshot.data!;
            if (activities.isEmpty) {
              return const Center(
                child: Text('Todavía no hay actividad registrada.'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity = activities[index];
                return _HistoryActivity(
                  activity: activity,
                  repository: repository,
                );
              },
            );
          },
        ),
      );
}

class _HistoryActivity extends StatelessWidget {
  const _HistoryActivity({
    required this.activity,
    required this.repository,
  });

  final TeachingActivity activity;
  final TeachingActivityRepository repository;

  @override
  Widget build(BuildContext context) => Card(
        child: ExpansionTile(
          leading: const Icon(Icons.history),
          title: Text('Actividad · ' + activity.subjectId),
          subtitle: Text(
            _dateLabel(activity.plannedStart) + ' · ' + activity.status.label,
          ),
          children: [
            StreamBuilder<List<ActivityStatusEvent>>(
              stream: repository.watchHistory(activity.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: LinearProgressIndicator(),
                  );
                }
                if (snapshot.data!.isEmpty) {
                  return const ListTile(title: Text('Sin eventos.'));
                }
                return Column(
                  children: [
                    for (final event in snapshot.data!)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          event.source == StatusEventSource.system
                              ? Icons.settings_outlined
                              : Icons.person_outline,
                        ),
                        title: Text(event.newStatus.label),
                        subtitle: Text(
                          _dateTimeLabel(event.occurredAt) +
                              (event.reason == null
                                  ? ''
                                  : '\n' + event.reason!),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      );

  String _dateLabel(DateTime date) =>
      date.day.toString().padLeft(2, '0') +
      '/' +
      date.month.toString().padLeft(2, '0') +
      '/' +
      date.year.toString();

  String _dateTimeLabel(DateTime date) =>
      _dateLabel(date) +
      ' ' +
      date.hour.toString().padLeft(2, '0') +
      ':' +
      date.minute.toString().padLeft(2, '0');
}
