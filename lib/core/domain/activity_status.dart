/// Estados de negocio de una afectación.
enum ActivityStatus {
  scheduled,
  upcoming,
  inProgress,
  awaitingOnTimeConfirmation,
  completedOnTime,
  completedLate,
  notExecuted,
  cancelled,
}

extension ActivityStatusLabel on ActivityStatus {
  String get label => switch (this) {
        ActivityStatus.scheduled => 'Programada',
        ActivityStatus.upcoming => 'Próxima',
        ActivityStatus.inProgress => 'En curso',
        ActivityStatus.awaitingOnTimeConfirmation => 'Sin confirmar en plazo',
        ActivityStatus.completedOnTime => 'Ejecutada en plazo',
        ActivityStatus.completedLate => 'Ejecutada fuera de plazo',
        ActivityStatus.notExecuted => 'No ejecutada',
        ActivityStatus.cancelled => 'Cancelada',
      };
}
