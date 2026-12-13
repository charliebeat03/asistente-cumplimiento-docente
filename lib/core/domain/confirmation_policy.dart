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

  /// El vencimiento sin evidencia nunca significa que no se ejecutó.
  static ActivityStatus statusWhenUnconfirmed({
    required DateTime plannedStart,
    required DateTime now,
  }) =>
      deadlineHasExpired(plannedStart: plannedStart, now: now)
          ? ActivityStatus.awaitingOnTimeConfirmation
          : ActivityStatus.scheduled;
}
