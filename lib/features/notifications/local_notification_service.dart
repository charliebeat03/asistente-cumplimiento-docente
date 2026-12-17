import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/activity_models.dart';

/// Recordatorios locales, sin servidor ni conexión a Internet.
class LocalNotificationService {
  LocalNotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
    _initialized = true;
  }

  int _stableId(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  Future<void> scheduleActivityReminder(
    TeachingActivity activity, {
    bool requestPermission = false,
  }) async {
    await initialize();
    if (requestPermission) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    }
    await cancelActivity(activity.id);
    final now = DateTime.now().toUtc();
    final base = _stableId(activity.id);
    final reminder =
        activity.plannedStart.add(const Duration(hours: 2, minutes: 30));
    final deadlineNotice =
        activity.plannedStart.add(const Duration(hours: 3, minutes: 1));

    if (reminder.isAfter(now)) {
      await _schedule(
        base,
        'Recordatorio de DocenTrack',
        'Tienes 30 minutos para confirmar la actividad docente.',
        reminder,
        activity.id,
      );
    }
    if (deadlineNotice.isAfter(now)) {
      await _schedule(
        base ^ 0x40000000,
        'Actividad pendiente de confirmar',
        'El plazo venció. Registra el resultado cuando puedas; no se marca automáticamente como no ejecutada.',
        deadlineNotice,
        activity.id,
      );
    }
  }

  Future<void> _schedule(
    int id,
    String title,
    String body,
    DateTime date,
    String payload,
  ) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(date.toUtc(), tz.UTC),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'docentrack_activity_reminders',
          'Recordatorios docentes',
          channelDescription:
              'Avisos locales sobre actividades y confirmaciones.',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFF00A98F),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  Future<void> cancelActivity(String activityId) async {
    await initialize();
    final base = _stableId(activityId);
    await _plugin.cancel(base);
    await _plugin.cancel(base ^ 0x40000000);
  }
}
