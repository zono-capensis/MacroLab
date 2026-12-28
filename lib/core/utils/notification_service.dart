import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:macrolab/core/theme/app_preferences_provider.dart';
import 'package:macrolab/core/utils/app_logger.dart';

/// Localized strings supplied to [NotificationService] so zero UI text is hardcoded.
class NotificationCopy {
  const NotificationCopy({
    required this.channelName,
    required this.channelDescription,
    required this.breakfastTitle,
    required this.breakfastBody,
    required this.lunchTitle,
    required this.lunchBody,
    required this.dinnerTitle,
    required this.dinnerBody,
    required this.waterTitle,
    required this.waterBody,
    required this.weighInTitle,
    required this.weighInBody,
  });

  final String channelName;
  final String channelDescription;
  final String breakfastTitle;
  final String breakfastBody;
  final String lunchTitle;
  final String lunchBody;
  final String dinnerTitle;
  final String dinnerBody;
  final String waterTitle;
  final String waterBody;
  final String weighInTitle;
  final String weighInBody;
}

/// Offline local notification scheduler using `flutter_local_notifications`
/// and `timezone`. Gracefully degrades on Linux/Desktop/Web without errors.
class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'macrolab_reminders';

  static const int _breakfastId = 101;
  static const int _lunchId = 102;
  static const int _dinnerId = 103;
  static const List<int> _waterIds = <int>[201, 202, 203, 204, 205, 206];
  static const List<int> _waterHours = <int>[9, 11, 13, 15, 17, 19];
  static const int _weighInId = 301;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> initialize() async {
    if (_initialized || !isSupportedPlatform) {
      return;
    }

    tz_data.initializeTimeZones();

    const InitializationSettings settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  /// Requests Android 13+ / iOS local notification permissions safely.
  Future<bool> requestPermissions() async {
    if (!isSupportedPlatform) {
      return true;
    }

    await initialize();

    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final bool? granted =
          await androidPlugin?.requestNotificationsPermission();
      return granted ?? true;
    }

    if (Platform.isIOS) {
      final IOSFlutterLocalNotificationsPlugin? iosPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      final bool? granted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }

    return true;
  }

  /// Synchronizes all scheduled local reminders with [prefs].
  Future<void> syncSchedules({
    required NotificationPreferences prefs,
    required NotificationCopy copy,
  }) async {
    if (!isSupportedPlatform) {
      return;
    }

    try {
      await initialize();

      // Clear previous reminder schedules before applying the updated ones.
      for (final int id in <int>[
        _breakfastId,
        _lunchId,
        _dinnerId,
        ..._waterIds,
        _weighInId,
      ]) {
        await _plugin.cancel(id: id);
      }

      final NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          copy.channelName,
          channelDescription: copy.channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      );

      if (prefs.mealRemindersEnabled) {
        await _scheduleDaily(
          id: _breakfastId,
          hour: prefs.breakfastHour,
          minute: prefs.breakfastMinute,
          title: copy.breakfastTitle,
          body: copy.breakfastBody,
          details: details,
        );
        await _scheduleDaily(
          id: _lunchId,
          hour: prefs.lunchHour,
          minute: prefs.lunchMinute,
          title: copy.lunchTitle,
          body: copy.lunchBody,
          details: details,
        );
        await _scheduleDaily(
          id: _dinnerId,
          hour: prefs.dinnerHour,
          minute: prefs.dinnerMinute,
          title: copy.dinnerTitle,
          body: copy.dinnerBody,
          details: details,
        );
      }

      if (prefs.waterRemindersEnabled) {
        for (int i = 0; i < _waterIds.length; i++) {
          await _scheduleDaily(
            id: _waterIds[i],
            hour: _waterHours[i],
            minute: 0,
            title: copy.waterTitle,
            body: copy.waterBody,
            details: details,
          );
        }
      }

      if (prefs.weeklyWeighInEnabled) {
        await _scheduleWeeklyMonday(
          id: _weighInId,
          hour: prefs.weighInHour,
          minute: prefs.weighInMinute,
          title: copy.weighInTitle,
          body: copy.weighInBody,
          details: details,
        );
      }
    } catch (e, st) {
      AppLogger.error(
        'NotificationService',
        e,
        st,
        'Failed scheduling local notifications',
      );
    }
  }

  Future<void> _scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required NotificationDetails details,
  }) async {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleWeeklyMonday({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required NotificationDetails details,
  }) async {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    while (scheduled.weekday != DateTime.monday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }
}

final Provider<NotificationService> notificationServiceProvider =
    Provider<NotificationService>((Ref ref) => NotificationService());
