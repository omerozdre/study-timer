import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/l10n.dart';

class StudyNotifications {
  StudyNotifications(this._messages);

  final AppLocalizations _messages;
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _notificationId = 1;
  static const _channelId = 'study_timer';
  static const _androidIcon = '@mipmap/ic_launcher';

  bool get supported =>
      !kIsWeb &&
      {
        TargetPlatform.android,
        TargetPlatform.iOS,
      }.contains(defaultTargetPlatform);

  Future<void> initialize() async {
    if (!supported) return;
    zones.initializeTimeZones();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings(_androidIcon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  Future<bool> requestPermission() async {
    if (!supported) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final allowed = await android.requestNotificationsPermission() ?? false;
      if (allowed && await android.canScheduleExactNotifications() == false) {
        await android.requestExactAlarmsPermission();
      }
      return allowed;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  Future<void> sync(DateTime? deadline, {required bool isBreak}) async {
    if (!supported) return;
    await _plugin.cancel(_notificationId);
    if (deadline == null || !deadline.isAfter(DateTime.now())) return;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final canScheduleExactly = await android?.canScheduleExactNotifications();
    await _plugin.zonedSchedule(
      _notificationId,
      isBreak
          ? _messages.breakCompleteNotificationTitle
          : _messages.studyCompleteNotificationTitle,
      isBreak
          ? _messages.breakCompleteNotificationBody
          : _messages.studyCompleteNotificationBody,
      tz.TZDateTime.from(deadline, tz.UTC),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _messages.timerNotificationChannelName,
          channelDescription: _messages.timerNotificationChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: canScheduleExactly == true
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
