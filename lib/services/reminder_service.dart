import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/day_of_week.dart';
import '../models/day_type_model.dart';
import '../utils/reminder_plan.dart';

abstract class ReminderScheduler {
  Future<void> initialize();

  Future<bool> requestPermissions();

  Future<void> rescheduleSchedule({
    required List<DayType> dayTypes,
    required Map<Weekday, String?> weekMapping,
  });

  Future<void> cancelAll();
}

class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String _channelId = 'time_block_reminders';
  static const String _channelName = 'Time block reminders';
  static const String _channelDescription =
      'Reminders at the start of each time block';

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fall back to the timezone package default.
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      windows: WindowsInitializationSettings(
        appName: 'ddx_schedule',
        appUserModelId: 'com.ddxschedule.ddx_schedule',
        guid: '4f2b1c8e-7d3a-4f6b-9c0e-2a8b1d4e5f6a',
      ),
      linux: LinuxInitializationSettings(defaultActionName: 'Open'),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return false;

    final notificationsGranted =
        await android.requestNotificationsPermission() ?? false;
    final canScheduleExact =
        await android.canScheduleExactNotifications() ?? false;
    if (!canScheduleExact) {
      await android.requestExactAlarmsPermission();
    }
    return notificationsGranted;
  }

  @override
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  @override
  Future<void> rescheduleSchedule({
    required List<DayType> dayTypes,
    required Map<Weekday, String?> weekMapping,
  }) async {
    final specs = planReminders(
      dayTypes: dayTypes,
      weekMapping: weekMapping,
      now: DateTime.now(),
    );
    await _plugin.cancelAll();

    if (kIsWeb) return;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final canScheduleExact =
            await android?.canScheduleExactNotifications() ?? false;
        final scheduleMode = canScheduleExact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle;
        for (final spec in specs) {
          await _plugin.zonedSchedule(
            id: spec.id,
            title: spec.title,
            body: spec.body,
            scheduledDate: tz.TZDateTime.from(spec.when, tz.local),
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                _channelId,
                _channelName,
                channelDescription: _channelDescription,
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
              ),
            ),
            androidScheduleMode: scheduleMode,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
      case TargetPlatform.windows:
        for (final spec in specs) {
          await _plugin.zonedSchedule(
            id: spec.id,
            title: spec.title,
            body: spec.body,
            scheduledDate: tz.TZDateTime.from(spec.when, tz.local),
            notificationDetails: const NotificationDetails(
              windows: WindowsNotificationDetails(
                scenario: WindowsNotificationScenario.reminder,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      default:
        break;
    }
  }
}
