/// Esquema inicial. Cada versión publicada debe conservar su migración.
///
/// Los catálogos se desactivan lógicamente. Las evidencias y eventos usan
/// ON DELETE RESTRICT para impedir que se pierda el historial por accidente.
const initialSchema = <String>[
  '''
  CREATE TABLE subjects (
    id TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL CHECK(length(trim(name)) > 0),
    code TEXT,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0, 1)),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
  )
  ''',
  '''
  CREATE TABLE student_groups (
    id TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL CHECK(length(trim(name)) > 0),
    description TEXT,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0, 1)),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
  )
  ''',
  '''
  CREATE TABLE activity_types (
    id TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL CHECK(length(trim(name)) > 0),
    description TEXT,
    is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0, 1)),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
  )
  ''',
  '''
  CREATE TABLE teaching_shifts (
    id TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL CHECK(length(trim(name)) > 0),
    start_minutes INTEGER NOT NULL CHECK(start_minutes BETWEEN 0 AND 1439),
    end_minutes INTEGER NOT NULL CHECK(end_minutes BETWEEN 1 AND 1440),
    weekdays_mask INTEGER NOT NULL CHECK(weekdays_mask BETWEEN 1 AND 127),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0, 1)),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    CHECK(end_minutes > start_minutes)
  )
  ''',
  '''
  CREATE TABLE teaching_activities (
    id TEXT PRIMARY KEY NOT NULL,
    planned_start TEXT NOT NULL,
    planned_end TEXT,
    subject_id TEXT NOT NULL REFERENCES subjects(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    group_id TEXT NOT NULL REFERENCES student_groups(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    activity_type_id TEXT NOT NULL REFERENCES activity_types(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    shift_id TEXT REFERENCES teaching_shifts(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    description TEXT,
    status TEXT NOT NULL CHECK(status IN (
      'scheduled', 'upcoming', 'inProgress',
      'awaitingOnTimeConfirmation', 'completedOnTime',
      'completedLate', 'notExecuted', 'cancelled'
    )),
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    CHECK(planned_end IS NULL OR planned_end >= planned_start)
  )
  ''',
  '''
  CREATE TABLE activity_evidences (
    id TEXT PRIMARY KEY NOT NULL,
    activity_id TEXT NOT NULL REFERENCES teaching_activities(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    confirmed_at TEXT NOT NULL,
    latitude REAL NOT NULL CHECK(latitude BETWEEN -90 AND 90),
    longitude REAL NOT NULL CHECK(longitude BETWEEN -180 AND 180),
    accuracy_meters REAL CHECK(accuracy_meters IS NULL OR accuracy_meters >= 0),
    location_captured_at TEXT NOT NULL,
    photo_path TEXT,
    notes TEXT,
    confirmation_type TEXT NOT NULL CHECK(confirmation_type IN ('onTime', 'late')),
    created_at TEXT NOT NULL
  )
  ''',
  '''
  CREATE TABLE activity_status_events (
    id TEXT PRIMARY KEY NOT NULL,
    activity_id TEXT NOT NULL REFERENCES teaching_activities(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    previous_status TEXT,
    new_status TEXT NOT NULL,
    occurred_at TEXT NOT NULL,
    reason TEXT,
    source TEXT NOT NULL CHECK(source IN ('user', 'system'))
  )
  ''',
  'CREATE INDEX idx_activities_planned_start ON teaching_activities(planned_start)',
  'CREATE INDEX idx_activities_status ON teaching_activities(status)',
  'CREATE INDEX idx_activities_subject ON teaching_activities(subject_id)',
  'CREATE INDEX idx_activities_group ON teaching_activities(group_id)',
  'CREATE INDEX idx_evidences_activity ON activity_evidences(activity_id)',
  'CREATE INDEX idx_status_events_activity_time ON activity_status_events(activity_id, occurred_at)',
];
