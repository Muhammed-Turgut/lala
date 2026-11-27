import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/core/models/teacher_preference_model.dart';
import 'package:lala/data/repositories/notification_repository.dart';
import 'package:lala/data/services/local_notification_service.dart';
import 'package:lala/data/services/notification_service.dart';
import 'package:lala/presentation/view_models/notification_view_model.dart';

class FakeNotificationRepository implements NotificationRepository {
  final _controller = StreamController<List<AppNotificationModel>>.broadcast();
  final List<AppNotificationModel> stored = [];
  final List<String> registeredTokens = [];

  void emit(List<AppNotificationModel> items) {
    stored
      ..clear()
      ..addAll(items);
    _controller.add(List.from(stored));
  }

  @override
  Stream<List<AppNotificationModel>> streamNotifications({
    required String uid,
    required NotificationRecipientRole role,
    int limit = 60,
  }) =>
      _controller.stream;

  @override
  Future<void> sendNotification(AppNotificationModel notification) async {
    stored.insert(0, notification);
    _controller.add(List.from(stored));
  }

  @override
  Future<void> sendNotificationsBatch(
    List<AppNotificationModel> notifications,
  ) async {
    stored.insertAll(0, notifications);
    _controller.add(List.from(stored));
  }

  @override
  Future<void> sendToClassParents({
    required String classId,
    required AppNotificationType type,
    required String title,
    required String body,
    String? className,
    String? targetEntityId,
    String? senderUid,
    String? senderName,
  }) async {}

  @override
  Future<int> sendAttendanceAlertsToParents({
    required String classId,
    String? className,
    required List<AttendanceRecordModel> records,
    String? senderUid,
    String? senderName,
  }) async =>
      0;

  @override
  Future<void> markAsRead({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  }) async {
    final idx = stored.indexWhere((n) => n.id == notificationId);
    if (idx >= 0) {
      stored[idx] = stored[idx].copyWith(isRead: true);
    }
  }

  @override
  Future<void> markAllAsRead({
    required String uid,
    required NotificationRecipientRole role,
  }) async {
    for (var i = 0; i < stored.length; i++) {
      stored[i] = stored[i].copyWith(isRead: true);
    }
  }

  @override
  Future<void> deleteNotification({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  }) async {
    stored.removeWhere((n) => n.id == notificationId);
  }

  @override
  Future<void> registerFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  }) async {
    registeredTokens.add(token);
  }

  @override
  Future<void> unregisterFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  }) async {
    registeredTokens.remove(token);
  }
}

class FakeLocalNotificationGateway implements LocalNotificationGateway {
  final _tapController = StreamController<AppNotificationModel>.broadcast();
  final _tokenController = StreamController<String>.broadcast();
  final List<AppNotificationModel> shownBanners = [];
  bool cancelledAll = false;
  int smartBagSyncCalls = 0;

  @override
  Stream<AppNotificationModel> get onNotificationTap => _tapController.stream;

  @override
  Stream<String> get onTokenRefresh => _tokenController.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getFcmToken() async => 'fcm-token-123';

  @override
  Future<void> showInstantNotification(
    AppNotificationModel notification,
  ) async {
    shownBanners.add(notification);
  }

  @override
  Future<void> syncParentSmartBagReminders({
    required bool enabled,
    required String studentName,
    required List<ScheduleItemModel> scheduleItems,
    String? classId,
  }) async {
    smartBagSyncCalls++;
  }

  @override
  Future<void> syncTeacherLessonReminders({
    required bool enabled,
    required List<ScheduleItemModel> scheduleItems,
  }) async {}

  @override
  Future<void> cancelAllScheduled() async {
    cancelledAll = true;
  }
}

void main() {
  group('AppNotificationModel & TeacherPreferenceModel', () {
    test('serializes payload JSON and preference map round-trip', () {
      final n = AppNotificationModel(
        id: 'n1',
        recipientUid: 'p1',
        recipientRole: NotificationRecipientRole.parent,
        type: AppNotificationType.attendanceAbsent,
        title: 'Devamsızlık Uyarısı',
        body: 'Zeynep derste yok olarak kaydedildi.',
        classId: '4a-id',
        studentId: 's1',
        createdAt: DateTime.utc(2026, 11, 27, 9, 0),
      );

      final parsed = AppNotificationModel.tryParsePayload(n.toPayloadJson());
      expect(parsed, isNotNull);
      expect(parsed!.id, 'n1');
      expect(parsed.type, AppNotificationType.attendanceAbsent);
      expect(parsed.studentId, 's1');

      const teacherPrefs = TeacherPreferenceModel(
        quietHoursEnabled: false,
        lessonReminderEnabled: true,
        smartBagAlertEnabled: false,
      );
      final restored = TeacherPreferenceModel.fromMap(teacherPrefs.toMap());
      expect(restored.toMap(), teacherPrefs.toMap());
    });
  });

  group('NotificationPolicy', () {
    test('evaluates overnight quiet hours (21:00 - 07:00) accurately', () {
      expect(
        NotificationPolicy.isWithinQuietHours(
          enabled: true,
          startHhMm: '21:00',
          endHhMm: '07:00',
          now: DateTime(2026, 11, 27, 22, 30),
        ),
        isTrue,
      );
      expect(
        NotificationPolicy.isWithinQuietHours(
          enabled: true,
          startHhMm: '21:00',
          endHhMm: '07:00',
          now: DateTime(2026, 11, 27, 6, 15),
        ),
        isTrue,
      );
      expect(
        NotificationPolicy.isWithinQuietHours(
          enabled: true,
          startHhMm: '21:00',
          endHhMm: '07:00',
          now: DateTime(2026, 11, 27, 13, 45),
        ),
        isFalse,
      );
    });

    test('respects attendanceInstantAlert toggle for parent banners', () {
      final absentNotif = AppNotificationModel(
        id: 'n-abs',
        recipientUid: 'p1',
        recipientRole: NotificationRecipientRole.parent,
        type: AppNotificationType.attendanceAbsent,
        title: 'Yoklama',
        body: 'YOK',
        createdAt: DateTime(2026, 11, 27, 10, 0),
      );

      expect(
        NotificationPolicy.shouldShowParentBanner(
          absentNotif,
          const ParentPreferenceModel(attendanceInstantAlert: false),
          now: DateTime(2026, 11, 27, 10, 0),
        ),
        isFalse,
      );
      expect(
        NotificationPolicy.shouldShowParentBanner(
          absentNotif,
          const ParentPreferenceModel(
            attendanceInstantAlert: true,
            quietHoursEnabled: true,
          ),
          now: DateTime(2026, 11, 27, 10, 0),
        ),
        isTrue,
      );
    });
  });

  group('NotificationViewModel', () {
    late FakeNotificationRepository repo;
    late FakeLocalNotificationGateway local;
    late NotificationViewModel viewModel;

    setUp(() {
      repo = FakeNotificationRepository();
      local = FakeLocalNotificationGateway();
      viewModel = NotificationViewModel(
        notificationService: NotificationService(repo),
        localNotificationService: local,
      );
    });

    tearDown(() {
      viewModel.dispose();
    });

    test(
        'registers FCM token, skips initial banner burst, and shows banner for new unread items',
        () async {
      await viewModel.bindUser(
        uid: 'p1',
        role: NotificationRecipientRole.parent,
        parentPrefs: const ParentPreferenceModel(quietHoursEnabled: false),
      );

      expect(repo.registeredTokens, contains('fcm-token-123'));

      // İlk snapshot (mevcut okunmamış bildirim banner fırlatmamalı)
      final existing = AppNotificationModel(
        id: 'old-1',
        recipientUid: 'p1',
        recipientRole: NotificationRecipientRole.parent,
        type: AppNotificationType.announcement,
        title: 'Eski Duyuru',
        body: 'İçerik',
        createdAt: DateTime.utc(2026, 11, 26),
      );
      repo.emit([existing]);
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.unreadCount, 1);
      expect(local.shownBanners, isEmpty);

      // Yeni düşen bildirim banner tetiklemeli
      final incoming = AppNotificationModel(
        id: 'new-2',
        recipientUid: 'p1',
        recipientRole: NotificationRecipientRole.parent,
        type: AppNotificationType.chatMessage,
        title: 'Yeni Mesaj',
        body: 'Merhaba',
        senderUid: 't1',
        createdAt: DateTime.utc(2026, 11, 27),
      );
      repo.emit([incoming, existing]);
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.unreadCount, 2);
      expect(local.shownBanners.length, 1);
      expect(local.shownBanners.first.id, 'new-2');

      // Kategori filtreleme ve tümünü okundu işaretleme
      viewModel.setFilter(NotificationCategoryFilter.messages);
      expect(viewModel.state.filteredNotifications.length, 1);

      await viewModel.markAllAsRead();
      expect(viewModel.state.unreadCount, 0);

      // Çıkış temizliği
      await viewModel.unbindAndCleanup();
      expect(repo.registeredTokens, isEmpty);
      expect(local.cancelledAll, isTrue);
    });
  });
}
