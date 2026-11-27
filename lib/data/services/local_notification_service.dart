import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/core/models/teacher_preference_model.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationPolicy {
  NotificationPolicy._();

  static int? _parseMinutes(String hhmm) {
    final parts = hhmm.trim().split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  static bool isWithinQuietHours({
    required bool enabled,
    required String startHhMm,
    required String endHhMm,
    DateTime? now,
  }) {
    if (!enabled) return false;
    final startMins = _parseMinutes(startHhMm);
    final endMins = _parseMinutes(endHhMm);
    if (startMins == null || endMins == null) return false;

    final current = now ?? DateTime.now();
    final nowMins = current.hour * 60 + current.minute;

    if (startMins <= endMins) {
      return nowMins >= startMins && nowMins < endMins;
    }
    // Geceyi aşan sessiz saat aralığı (Örn: 21:00 - 07:00)
    return nowMins >= startMins || nowMins < endMins;
  }

  static bool shouldShowParentBanner(
    AppNotificationModel notification,
    ParentPreferenceModel prefs, {
    DateTime? now,
  }) {
    if (notification.type.isAttendance && !prefs.attendanceInstantAlert) {
      return false;
    }
    if (isWithinQuietHours(
      enabled: prefs.quietHoursEnabled,
      startHhMm: prefs.quietHoursStart,
      endHhMm: prefs.quietHoursEnd,
      now: now,
    )) {
      return false;
    }
    return true;
  }

  static bool shouldShowTeacherBanner(
    AppNotificationModel notification,
    TeacherPreferenceModel prefs, {
    DateTime? now,
  }) {
    if (isWithinQuietHours(
      enabled: prefs.quietHoursEnabled,
      startHhMm: prefs.quietHoursStart,
      endHhMm: prefs.quietHoursEnd,
      now: now,
    )) {
      return false;
    }
    return true;
  }
}

abstract interface class LocalNotificationGateway {
  Stream<AppNotificationModel> get onNotificationTap;
  Stream<String> get onTokenRefresh;

  Future<void> initialize();
  Future<String?> getFcmToken();
  Future<void> showInstantNotification(AppNotificationModel notification);
  Future<void> syncParentSmartBagReminders({
    required bool enabled,
    required String studentName,
    required List<ScheduleItemModel> scheduleItems,
    String? classId,
  });
  Future<void> syncTeacherLessonReminders({
    required bool enabled,
    required List<ScheduleItemModel> scheduleItems,
  });
  Future<void> cancelAllScheduled();
}

class LocalNotificationService implements LocalNotificationGateway {
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    this._messaging,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'lala_notifications_channel';
  static const String channelName = 'Lala Bildirimleri';
  static const String channelDescription =
      'Yoklama, ödev, duyuru, ders ve mesaj bildirimleri';

  static const int _smartBagBaseId = 10000;
  static const int _smartBagSlotCount = 14;
  static const int _teacherReminderBaseId = 20000;
  static const int _teacherReminderSlotCount = 45;

  final FlutterLocalNotificationsPlugin _plugin;
  final FirebaseMessaging? _messaging;

  bool _isInitialized = false;
  final StreamController<AppNotificationModel> _tapController =
      StreamController<AppNotificationModel>.broadcast();

  FirebaseMessaging get _fcm => _messaging ?? FirebaseMessaging.instance;

  @override
  Stream<AppNotificationModel> get onNotificationTap => _tapController.stream;

  @override
  Stream<String> get onTokenRefresh {
    try {
      return _fcm.onRegistered;
    } catch (_) {
      return const Stream.empty();
    }
  }

  bool get _supportsMobileNotifications =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      tz_data.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
      } catch (_) {}

      const androidSettings =
          AndroidInitializationSettings('@mipmap/launcher_icon');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Bildirimi Aç',
      );

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: androidSettings,
          iOS: iosSettings,
          linux: linuxSettings,
        ),
        onDidReceiveNotificationResponse: (response) {
          final parsed = AppNotificationModel.tryParsePayload(response.payload);
          if (parsed != null) {
            _tapController.add(parsed);
          }
        },
      );

      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.requestNotificationsPermission();

        const androidChannel = AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        );
        await androidImpl?.createNotificationChannel(androidChannel);
      }

      if (_supportsMobileNotifications) {
        await _setupFirebaseMessagingListeners();
      }
    } catch (e) {
      debugPrint('LocalNotificationService.initialize error: $e');
    }
  }

  Future<void> _setupFirebaseMessagingListeners() async {
    try {
      await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (message.notification == null && message.data.isEmpty) return;
        final model = _remoteMessageToModel(message);
        if (model.body.isEmpty && message.notification == null) return;
        showInstantNotification(model);
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _tapController.add(_remoteMessageToModel(message));
      });

      final initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        _tapController.add(_remoteMessageToModel(initialMessage));
      }
    } catch (e) {
      debugPrint('_setupFirebaseMessagingListeners error: $e');
    }
  }

  AppNotificationModel _remoteMessageToModel(RemoteMessage message) {
    final data = message.data;
    return AppNotificationModel(
      id: data['id']?.toString() ??
          message.messageId ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      recipientUid: data['recipientUid']?.toString() ?? '',
      recipientRole: NotificationRecipientRole.fromString(
        data['recipientRole']?.toString(),
      ),
      type: AppNotificationType.fromString(data['type']?.toString()),
      title: message.notification?.title ??
          data['title']?.toString() ??
          'Lala Bildirimi',
      body: message.notification?.body ?? data['body']?.toString() ?? '',
      classId: data['classId']?.toString(),
      studentId: data['studentId']?.toString(),
      targetEntityId: data['targetEntityId']?.toString(),
      createdAt: DateTime.now(),
    );
  }

  NotificationDetails _defaultDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/launcher_icon',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  @override
  Future<String?> getFcmToken() async {
    if (!_supportsMobileNotifications) return null;
    try {
      return await _fcm.getToken();
    } catch (e) {
      debugPrint('getFcmToken error: $e');
      return null;
    }
  }

  @override
  Future<void> showInstantNotification(AppNotificationModel notification) async {
    await initialize();
    try {
      final intId = notification.id.hashCode & 0x7FFFFFFF;
      await _plugin.show(
        id: intId,
        title: notification.title,
        body: notification.body,
        notificationDetails: _defaultDetails(),
        payload: notification.toPayloadJson(),
      );
    } catch (e) {
      debugPrint('showInstantNotification error: $e');
    }
  }

  tz.TZDateTime _nextInstanceOfWeekdayAndTime({
    required int isoWeekday, // 1 = Monday .. 7 = Sunday
    required int hour,
    required int minute,
  }) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    while (scheduled.weekday != isoWeekday || !scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  @override
  Future<void> syncParentSmartBagReminders({
    required bool enabled,
    required String studentName,
    required List<ScheduleItemModel> scheduleItems,
    String? classId,
  }) async {
    await initialize();
    if (!_supportsMobileNotifications) return;

    try {
      for (var i = 0; i < _smartBagSlotCount; i++) {
        await _plugin.cancel(id: _smartBagBaseId + i);
      }
      if (!enabled || studentName.trim().isEmpty) return;

      final details = _defaultDetails();
      final cleanStudent = studentName.trim();

      // Pazartesi (0) .. Cuma (4) ders günleri için akşam 20:00 ve sabah 07:30 hatırlatıcısı
      for (var dayIndex = 0; dayIndex < 5; dayIndex++) {
        final courses = scheduleItems
            .where((item) => item.dayIndex == dayIndex)
            .map((item) => item.courseName.trim())
            .where((name) => name.isNotEmpty)
            .toSet()
            .toList();

        // Bir önceki akşam 20:00 (Pazar=7 .. Perşembe=4)
        final eveningWeekday = dayIndex == 0 ? DateTime.sunday : dayIndex;
        final eveningDate = _nextInstanceOfWeekdayAndTime(
          isoWeekday: eveningWeekday,
          hour: 20,
          minute: 0,
        );
        final eveningBody = courses.isNotEmpty
            ? '$cleanStudent için yarın ${courses.join(", ")} dersleri var. Okul çantası hazır mı?'
            : '$cleanStudent için yarınki okul çantası ve ders malzemeleri hazır mı?';

        final payloadModel = AppNotificationModel(
          id: 'smart_bag_evening_$dayIndex',
          recipientUid: '',
          recipientRole: NotificationRecipientRole.parent,
          type: AppNotificationType.smartBagReminder,
          title: 'Akıllı Çanta Hazırlığı',
          body: eveningBody,
          classId: classId,
          createdAt: DateTime.now(),
        );

        await _plugin.zonedSchedule(
          id: _smartBagBaseId + dayIndex,
          title: 'Akıllı Çanta Hazırlığı',
          body: eveningBody,
          scheduledDate: eveningDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: payloadModel.toPayloadJson(),
        );

        // Aynı sabah 07:30 (Pazartesi=1 .. Cuma=5)
        final morningWeekday = dayIndex + 1;
        final morningDate = _nextInstanceOfWeekdayAndTime(
          isoWeekday: morningWeekday,
          hour: 7,
          minute: 30,
        );
        final morningBody = courses.isNotEmpty
            ? 'Günaydın! Bugün $cleanStudent\'in ${courses.take(3).join(", ")} dersleri var.'
            : 'Günaydın! $cleanStudent için çanta kontrolünü unutmayın.';

        await _plugin.zonedSchedule(
          id: _smartBagBaseId + 5 + dayIndex,
          title: 'Sabah Çanta Kontrolü',
          body: morningBody,
          scheduledDate: morningDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: payloadModel.toPayloadJson(),
        );
      }
    } catch (e) {
      debugPrint('syncParentSmartBagReminders error: $e');
    }
  }

  @override
  Future<void> syncTeacherLessonReminders({
    required bool enabled,
    required List<ScheduleItemModel> scheduleItems,
  }) async {
    await initialize();
    if (!_supportsMobileNotifications) return;

    try {
      for (var i = 0; i < _teacherReminderSlotCount; i++) {
        await _plugin.cancel(id: _teacherReminderBaseId + i);
      }
      if (!enabled || scheduleItems.isEmpty) return;

      final details = _defaultDetails();
      final itemsToSchedule = scheduleItems.take(_teacherReminderSlotCount);
      var offset = 0;

      for (final item in itemsToSchedule) {
        if (item.dayIndex < 0 || item.dayIndex > 4) continue;
        final startMins = NotificationPolicy._parseMinutes(item.startTime);
        if (startMins == null) continue;

        final reminderMins = (startMins - 10).clamp(0, 23 * 60 + 59);
        final reminderHour = reminderMins ~/ 60;
        final reminderMinute = reminderMins % 60;
        final isoWeekday = item.dayIndex + 1;

        final scheduledDate = _nextInstanceOfWeekdayAndTime(
          isoWeekday: isoWeekday,
          hour: reminderHour,
          minute: reminderMinute,
        );

        final classLabel =
            (item.className != null && item.className!.trim().isNotEmpty)
                ? item.className!.trim()
                : 'Sınıf';
        final body =
            '10 dk sonra $classLabel · ${item.courseName} dersiniz başlıyor. Yoklama hazırlığı için dokunun.';

        final payloadModel = AppNotificationModel(
          id: 'lesson_reminder_${item.id}',
          recipientUid: '',
          recipientRole: NotificationRecipientRole.teacher,
          type: AppNotificationType.lessonReminder,
          title: 'Ders & Yoklama Hatırlatıcısı',
          body: body,
          classId: item.classId,
          createdAt: DateTime.now(),
        );

        await _plugin.zonedSchedule(
          id: _teacherReminderBaseId + offset,
          title: 'Ders & Yoklama Hatırlatıcısı',
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: payloadModel.toPayloadJson(),
        );
        offset++;
      }
    } catch (e) {
      debugPrint('syncTeacherLessonReminders error: $e');
    }
  }

  @override
  Future<void> cancelAllScheduled() async {
    if (!_supportsMobileNotifications) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('cancelAllScheduled error: $e');
    }
  }
}
