import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance =
      NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ================= INIT =================

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings);
  }

  // ================= PERMISSIONS (ANDROID 13+) =================

  Future<void> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  // ================= VERIFICAR PERMISOS =================

  Future<bool> canScheduleExactAlarms() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      final bool? canSchedule = await androidImplementation.canScheduleExactNotifications();
      return canSchedule ?? false;
    }
    return true;
  }

  // ================= SIMPLE NOTIFICATION =================

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'alertaguard_channel',
      'Alertas AlertaGuard',
      channelDescription: 'Notificaciones generales',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  // ================= SCHEDULED =================

  Future<void> scheduleShiftReminder() async {
    final canSchedule = await canScheduleExactAlarms();
    if (!canSchedule) {
      print('⚠️ No se pueden programar alarmas exactas');
      return;
    }

    await _schedule(
      id: 1,
      title: 'Turno',
      body: 'Revisa tus turnos de hoy',
      hour: 6,
    );
  }

  Future<void> schedulePaymentReminder() async {
    final canSchedule = await canScheduleExactAlarms();
    if (!canSchedule) {
      print('⚠️ No se pueden programar alarmas exactas');
      return;
    }

    await _schedule(
      id: 2,
      title: 'Pago',
      body: 'Verifica tu pago',
      hour: 9,
    );
  }

  Future<void> scheduleHealthReminder() async {
    final canSchedule = await canScheduleExactAlarms();
    if (!canSchedule) {
      print('⚠️ No se pueden programar alarmas exactas');
      return;
    }

    await _schedule(
      id: 3,
      title: 'Salud',
      body: 'Recuerda hidratarte',
      hour: 12,
    );
  }

  Future<void> scheduleWeeklySummary() async {
    final canSchedule = await canScheduleExactAlarms();
    if (!canSchedule) {
      print('⚠️ No se pueden programar alarmas exactas');
      return;
    }

    await _schedule(
      id: 4,
      title: 'Resumen semanal',
      body: 'Consulta tu resumen laboral',
      hour: 18,
      weekday: DateTime.sunday,
    );
  }

  // ================= INTERNAL =================

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required int hour,
    int? weekday,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
    );

    if (weekday != null) {
      while (scheduledDate.weekday != weekday) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }
    } else if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'alertaguard_channel',
      'Alertas AlertaGuard',
      channelDescription: 'Notificaciones programadas',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents:
          weekday != null ? DateTimeComponents.dayOfWeekAndTime : null,
    );
  }
}