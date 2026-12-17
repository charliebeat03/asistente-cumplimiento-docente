import '../../core/domain/activity_status.dart';

enum ConfirmationType { onTime, late }

enum StatusEventSource { user, system }

class TeachingActivity {
  const TeachingActivity({
    required this.id,
    required this.plannedStart,
    this.plannedEnd,
    required this.subjectId,
    required this.groupId,
    required this.activityTypeId,
    this.shiftId,
    this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
  final String id;
  final DateTime plannedStart;
  final DateTime? plannedEnd;
  final String subjectId;
  final String groupId;
  final String activityTypeId;
  final String? shiftId;
  final String? description;
  final ActivityStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class ActivityEvidence {
  const ActivityEvidence({
    required this.id,
    required this.activityId,
    required this.confirmedAt,
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
    required this.locationCapturedAt,
    this.photoPath,
    this.notes,
    required this.confirmationType,
  });
  final String id;
  final String activityId;
  final DateTime confirmedAt;
  final double latitude;
  final double longitude;
  final double? accuracyMeters;
  final DateTime locationCapturedAt;
  final String? photoPath;
  final String? notes;

  /// El repositorio vuelve a calcularlo con ConfirmationPolicy; este campo
  /// sirve como dato de entrada/serialización, no como autoridad de negocio.
  final ConfirmationType confirmationType;
}

class ActivityStatusEvent {
  const ActivityStatusEvent({
    required this.id,
    required this.activityId,
    this.previousStatus,
    required this.newStatus,
    required this.occurredAt,
    this.reason,
    required this.source,
  });
  final String id;
  final String activityId;
  final ActivityStatus? previousStatus;
  final ActivityStatus newStatus;
  final DateTime occurredAt;
  final String? reason;
  final StatusEventSource source;
}
