import 'activity_status.dart';

/// Política central del plazo de confirmación de tres horas.
abstract final class ConfirmationPolicy {
  static const allowedWindow = Duration(hours: 3);

  static DateTime deadlineFor(DateTime plannedStart) =>
      plannedStart.add(allowedWindow);

  /// Una confirmación exactamente en el límite todavía está en plazo.
  static bool isWithinDeadline({
    required DateTime plannedStart,
    required DateTime confirmedAt,
  }) =>
      !confirmedAt.isAfter(deadlineFor(plannedStart));

  static bool deadlineHasExpired({
    required DateTime plannedStart,
    required DateTime now,
  }) =>
      now.isAfter(deadlineFor(plannedStart));

  static ActivityStatus classifyConfirmation({
    required DateTime plannedStart,
    required DateTime confirmedAt,
  }) =>
      isWithinDeadline(plannedStart: plannedStart, confirmedAt: confirmedAt)
          ? ActivityStatus.completedOnTime
          : ActivityStatus.completedLate;

  /// Antes del inicio queda programada; desde el inicio hasta el límite,
  /// en curso; después del límite sin evidencia, sin confirmar en plazo.
  /// Nunca convierte automáticamente el vencimiento en no ejecutada.
  static ActivityStatus statusWhenUnconfirmed({
    required DateTime plannedStart,
    required DateTime now,
  }) {
    if (now.isBefore(plannedStart)) return ActivityStatus.scheduled;
    if (deadlineHasExpired(plannedStart: plannedStart, now: now)) {
      return ActivityStatus.awaitingOnTimeConfirmation;
    }
    return ActivityStatus.inProgress;
  }
}
