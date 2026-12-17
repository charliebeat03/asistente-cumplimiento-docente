class Subject {
  const Subject(
      {required this.id, required this.name, this.code, this.isActive = true});
  final String id;
  final String name;
  final String? code;
  final bool isActive;
}

class StudentGroup {
  const StudentGroup(
      {required this.id,
      required this.name,
      this.description,
      this.isActive = true});
  final String id;
  final String name;
  final String? description;
  final bool isActive;
}

class ActivityType {
  const ActivityType(
      {required this.id,
      required this.name,
      this.description,
      this.isActive = true});
  final String id;
  final String name;
  final String? description;
  final bool isActive;
}

class TeachingShift {
  const TeachingShift({
    required this.id,
    required this.name,
    required this.startMinutes,
    required this.endMinutes,
    required this.weekdays,
    this.isActive = true,
  });
  final String id;
  final String name;
  final int startMinutes;
  final int endMinutes;

  /// Días según DateTime.weekday: lunes=1 ... domingo=7.
  final Set<int> weekdays;
  final bool isActive;
}
