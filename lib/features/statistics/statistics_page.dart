import 'package:flutter/material.dart';

import '../../app/docentrack_mark.dart';
import '../../core/domain/activity_status.dart';
import '../../data/models/activity_models.dart';
import '../../data/repositories/teaching_activity_repository.dart';

/// Indicadores calculados desde las actividades locales persistidas.
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key, required this.repository});

  final TeachingActivityRepository repository;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month);
    final to = DateTime(now.year, now.month + 1);
    return Scaffold(
      appBar: docenTrackAppBar('Estadísticas'),
      body: StreamBuilder<List<TeachingActivity>>(
        stream: repository.watchRange(from, to),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('No se pudieron calcular las estadísticas.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final activities = snapshot.data!;
          final completed = activities
              .where((item) =>
                  item.status == ActivityStatus.completedOnTime ||
                  item.status == ActivityStatus.completedLate)
              .length;
          final onTime = activities
              .where((item) => item.status == ActivityStatus.completedOnTime)
              .length;
          final late = activities
              .where((item) => item.status == ActivityStatus.completedLate)
              .length;
          final notExecuted = activities
              .where((item) => item.status == ActivityStatus.notExecuted)
              .length;
          final pending = activities
              .where((item) =>
                  item.status == ActivityStatus.scheduled ||
                  item.status == ActivityStatus.upcoming ||
                  item.status == ActivityStatus.inProgress ||
                  item.status == ActivityStatus.awaitingOnTimeConfirmation)
              .length;
          final resolved = completed + notExecuted;
          final rate = resolved == 0 ? 0.0 : completed / resolved;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _monthLabel(now),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Indicadores calculados con los datos guardados en este dispositivo.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cumplimiento registrado'),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${(rate * 100).round()}%',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                  color: const Color(0xFF00A98F),
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Text('$completed de $resolved resultados'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: rate,
                          minHeight: 10,
                          backgroundColor: const Color(0xFFE7EEF5),
                          color: const Color(0xFF00A98F),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        resolved == 0
                            ? 'Aún no hay resultados definitivos este mes.'
                            : 'Porcentaje de actividades ejecutadas entre las que ya tienen resultado.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 6,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  // Altura fija suficiente para etiquetas y escalado de texto.
                  mainAxisExtent: 142,
                ),
                itemBuilder: (context, index) {
                  final tiles = [
                    _StatisticTile(
                      title: 'Registradas',
                      value: activities.length,
                      icon: Icons.event_note_outlined,
                      color: const Color(0xFF245B8F),
                    ),
                    _StatisticTile(
                      title: 'En plazo',
                      value: onTime,
                      icon: Icons.verified_outlined,
                      color: const Color(0xFF00A98F),
                    ),
                    _StatisticTile(
                      title: 'Fuera de plazo',
                      value: late,
                      icon: Icons.schedule_outlined,
                      color: const Color(0xFFDE9632),
                    ),
                    _StatisticTile(
                      title: 'No ejecutadas',
                      value: notExecuted,
                      icon: Icons.event_busy_outlined,
                      color: const Color(0xFFB94A55),
                    ),
                    _StatisticTile(
                      title: 'Pendientes',
                      value: pending,
                      icon: Icons.pending_actions_outlined,
                      color: const Color(0xFF62748A),
                    ),
                    _StatisticTile(
                      title: 'Total ejecutadas',
                      value: completed,
                      icon: Icons.task_alt_outlined,
                      color: const Color(0xFF1687C9),
                    ),
                  ];
                  return tiles[index];
                },
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Cómo se calcula'),
                  subtitle: const Text(
                    'El cumplimiento usa resultados definitivos. Las actividades sin confirmar en plazo permanecen pendientes y no se cuentan como no ejecutadas.',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _monthLabel(DateTime date) {
    const names = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return '${names[date.month - 1]} ${date.year}';
  }
}

class _StatisticTile extends StatelessWidget {
  const _StatisticTile({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 7),
              Text(
                value.toString(),
                maxLines: 1,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    title,
                    softWrap: true,
                    maxLines: 2,
                    overflow: TextOverflow.visible,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          height: 1.15,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
