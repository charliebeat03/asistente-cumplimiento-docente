import 'package:flutter/material.dart';

/// Dashboard visual inicial. Los registros son demostrativos hasta integrar
/// el contrato del repositorio de actividades.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Resumen docente')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            now.hour < 12 ? '¡Buenos días!' : '¡Bienvenido!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Este es el resumen de tu actividad docente.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: theme.colorScheme.primary,
            child: ListTile(
              contentPadding: const EdgeInsets.all(18),
              leading: const Icon(
                Icons.calendar_month_rounded,
                color: Colors.white,
                size: 34,
              ),
              title: Text(
                'HOY · ${now.day} / ${now.month}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                'Tienes 3 actividades en tu agenda.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Tu cumplimiento',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'Programadas',
                  count: '8',
                  icon: Icons.event_note,
                  color: Color(0xFF245B8F),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  title: 'Confirmadas',
                  count: '5',
                  icon: Icons.check_circle_outline,
                  color: Color(0xFF23845B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'En curso',
                  count: '2',
                  icon: Icons.timelapse,
                  color: Color(0xFFB7791F),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  title: 'Sin confirmar',
                  count: '1',
                  icon: Icons.pending_actions,
                  color: Color(0xFF9A5B20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Próximas actividades',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const _ActivityCard(
            name: 'Matemática',
            group: '10mo A · Clase',
            time: '10:00 a. m.',
            status: 'Programada',
            icon: Icons.calculate_outlined,
          ),
          const _ActivityCard(
            name: 'Física',
            group: '11no B · Práctica',
            time: '1:00 p. m.',
            status: 'Programada',
            icon: Icons.science_outlined,
          ),
          const _ActivityCard(
            name: 'Historia',
            group: '10mo B · Consulta',
            time: '3:00 p. m.',
            status: 'En curso',
            icon: Icons.menu_book_outlined,
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String title;
  final String count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(
              count,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.name,
    required this.group,
    required this.time,
    required this.status,
    required this.icon,
  });

  final String name;
  final String group;
  final String time;
  final String status;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            icon,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(name),
        subtitle: Text('$group · $status'),
        trailing: Text(time, style: theme.textTheme.labelMedium),
      ),
    );
  }
}
