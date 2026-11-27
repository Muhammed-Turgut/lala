import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/parent_preference_model.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/core/models/teacher_preference_model.dart';
import 'package:lala/data/services/local_notification_service.dart';
import 'package:lala/data/services/notification_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

enum NotificationCategoryFilter {
  all,
  unread,
  attendance,
  classroom,
  messages,
}

class NotificationState extends BaseState {
  const NotificationState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.notifications = const [],
    this.activeRole = NotificationRecipientRole.parent,
    this.filter = NotificationCategoryFilter.all,
  });

  final List<AppNotificationModel> notifications;
  final NotificationRecipientRole activeRole;
  final NotificationCategoryFilter filter;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  List<AppNotificationModel> get filteredNotifications {
    switch (filter) {
      case NotificationCategoryFilter.all:
        return notifications;
      case NotificationCategoryFilter.unread:
        return notifications.where((n) => !n.isRead).toList();
      case NotificationCategoryFilter.attendance:
        return notifications.where((n) => n.type.isAttendance).toList();
      case NotificationCategoryFilter.classroom:
        return notifications
            .where(
              (n) =>
                  n.type == AppNotificationType.announcement ||
                  n.type == AppNotificationType.homeworkAssigned ||
                  n.type == AppNotificationType.homeworkCompleted ||
                  n.type == AppNotificationType.curriculumCompleted ||
                  n.type == AppNotificationType.teacherJoinRequest ||
                  n.type == AppNotificationType.teacherJoinApproved,
            )
            .toList();
      case NotificationCategoryFilter.messages:
        return notifications
            .where((n) => n.type == AppNotificationType.chatMessage)
            .toList();
    }
  }

  @override
  NotificationState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    List<AppNotificationModel>? notifications,
    NotificationRecipientRole? activeRole,
    NotificationCategoryFilter? filter,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      notifications: notifications ?? this.notifications,
      activeRole: activeRole ?? this.activeRole,
      filter: filter ?? this.filter,
    );
  }
}

class NotificationViewModel extends BaseViewModel<NotificationState> {
  NotificationViewModel({
    required this._notificationService,
    required LocalNotificationGateway localNotificationService,
  })  : _localService = localNotificationService,
        super(const NotificationState());

  final NotificationService _notificationService;
  final LocalNotificationGateway _localService;

  StreamSubscription<List<AppNotificationModel>>? _inboxSub;
  StreamSubscription<String>? _tokenRefreshSub;

  String? _activeUid;
  NotificationRecipientRole? _boundRole;
  String? _registeredToken;
  int _bindGeneration = 0;
  bool _initialSnapshotProcessed = false;
  final Set<String> _seenNotificationIds = <String>{};

  ParentPreferenceModel _parentPreferences = const ParentPreferenceModel();
  TeacherPreferenceModel _teacherPreferences = const TeacherPreferenceModel();

  String _lastSmartBagSignature = '';
  String _lastTeacherLessonSignature = '';

  Stream<AppNotificationModel> get onNotificationTap =>
      _localService.onNotificationTap;

  void updateParentPreferences(ParentPreferenceModel prefs) {
    _parentPreferences = prefs;
  }

  void updateTeacherPreferences(TeacherPreferenceModel prefs) {
    _teacherPreferences = prefs;
  }

  Future<void> bindUser({
    required String uid,
    required NotificationRecipientRole role,
    ParentPreferenceModel? parentPrefs,
    TeacherPreferenceModel? teacherPrefs,
  }) async {
    if (parentPrefs != null) _parentPreferences = parentPrefs;
    if (teacherPrefs != null) _teacherPreferences = teacherPrefs;
    if (uid.isEmpty) return;

    if (_activeUid == uid && _boundRole == role && _inboxSub != null) {
      return;
    }

    final gen = ++_bindGeneration;
    _activeUid = uid;
    _boundRole = role;
    _initialSnapshotProcessed = false;
    _seenNotificationIds.clear();

    _inboxSub?.cancel();
    _tokenRefreshSub?.cancel();

    state = state.copyWith(
      isLoading: true,
      activeRole: role,
      clearError: true,
      clearErrorMessage: true,
    );

    // Gerçek zamanlı Firestore bildirim akışını izin/token beklemeden hemen başlat
    _inboxSub = _notificationService
        .streamNotifications(uid: uid, role: role)
        .listen(
      (items) {
        if (!_initialSnapshotProcessed) {
          _initialSnapshotProcessed = true;
          for (final item in items) {
            _seenNotificationIds.add(item.id);
          }
        } else {
          for (final item in items) {
            final isNew = _seenNotificationIds.add(item.id);
            if (isNew && !item.isRead && item.senderUid != uid) {
              _maybeShowLocalBanner(item, role);
            }
          }
        }
        state = state.copyWith(
          notifications: items,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      },
      onError: (e) {
        debugPrint('NotificationViewModel._inboxSub error: $e');
        _inboxSub = null;
        handleError(e);
      },
    );

    await _localService.initialize();
    if (gen != _bindGeneration || _activeUid != uid) return;

    await _syncFcmToken(uid, role);
    if (gen != _bindGeneration || _activeUid != uid) return;

    _tokenRefreshSub = _localService.onTokenRefresh.listen((newToken) {
      if (_activeUid != null && _boundRole != null) {
        _registeredToken = newToken;
        _notificationService.registerFcmToken(
          uid: _activeUid!,
          role: _boundRole!,
          token: newToken,
        );
      }
    });
  }

  /// Sohbet kanalına karşı taraftan yeni mesaj düştüğünde, bildirim kutusu kaydı
  /// gecikse veya oluşmasa bile tekil (deduplicated) yerel bildirim ve kutu kaydı üretir.
  Future<void> handleIncomingChatActivity(
    ChatItemModel chat,
    String recipientUid,
  ) async {
    if (recipientUid.isEmpty) return;
    if (chat.lastSenderUid == null || chat.lastSenderUid == recipientUid) {
      return;
    }

    final msgKey =
        (chat.lastMessageId != null && chat.lastMessageId!.isNotEmpty)
            ? chat.lastMessageId!
            : '${chat.id}_${chat.lastMessageTime?.millisecondsSinceEpoch ?? 0}';
    final notifId = 'chat_msg_$msgKey';

    // Göndericinin yazdığı inbox bildirimi zaten ulaştıysa tekrarlama
    if (_seenNotificationIds.contains(notifId)) return;

    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (_activeUid != recipientUid || _boundRole == null) return;
    if (!_seenNotificationIds.add(notifId)) return;

    final role = _boundRole!;
    final senderLabel = (chat.lastSenderName != null &&
            chat.lastSenderName!.trim().isNotEmpty)
        ? chat.lastSenderName!.trim()
        : chat.displayTitleFor(recipientUid);
    final title = role == NotificationRecipientRole.parent
        ? '$senderLabel (Öğretmen Mesajı)'
        : '$senderLabel (Veli Mesajı)';

    final fallbackNotification = AppNotificationModel(
      id: notifId,
      recipientUid: recipientUid,
      recipientRole: role,
      type: AppNotificationType.chatMessage,
      title: title,
      body: chat.lastMessage,
      className: chat.className,
      studentId: chat.studentId,
      studentName: chat.studentName,
      targetEntityId: chat.id,
      senderUid: chat.lastSenderUid,
      senderName: senderLabel,
      createdAt: chat.lastMessageTime ?? DateTime.now(),
    );

    _maybeShowLocalBanner(fallbackNotification, role);

    if (state.notifications.every((n) => n.id != notifId)) {
      state = state.copyWith(
        notifications: [fallbackNotification, ...state.notifications],
      );
    }

    try {
      await _notificationService.sendNotification(fallbackNotification);
    } catch (e) {
      debugPrint('handleIncomingChatActivity persist fallback error: $e');
    }
  }

  Future<void> _syncFcmToken(
    String uid,
    NotificationRecipientRole role,
  ) async {
    final token = await _localService.getFcmToken();
    if (token != null && token.isNotEmpty) {
      _registeredToken = token;
      await _notificationService.registerFcmToken(
        uid: uid,
        role: role,
        token: token,
      );
    }
  }

  void _maybeShowLocalBanner(
    AppNotificationModel item,
    NotificationRecipientRole role,
  ) {
    final allowed = role == NotificationRecipientRole.parent
        ? NotificationPolicy.shouldShowParentBanner(item, _parentPreferences)
        : NotificationPolicy.shouldShowTeacherBanner(item, _teacherPreferences);

    if (allowed) {
      _localService.showInstantNotification(item);
    }
  }

  void setFilter(NotificationCategoryFilter filter) {
    if (state.filter == filter) return;
    state = state.copyWith(filter: filter);
  }

  Future<void> markAsRead(String notificationId) async {
    final uid = _activeUid;
    final role = _boundRole;
    if (uid == null || role == null || notificationId.isEmpty) return;

    final updated = state.notifications
        .map((n) => n.id == notificationId ? n.copyWith(isRead: true) : n)
        .toList();
    state = state.copyWith(notifications: updated);

    await _notificationService.markAsRead(
      uid: uid,
      role: role,
      notificationId: notificationId,
    );
  }

  Future<void> markAllAsRead() async {
    final uid = _activeUid;
    final role = _boundRole;
    if (uid == null || role == null || state.unreadCount == 0) return;

    final updated =
        state.notifications.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(notifications: updated);

    await _notificationService.markAllAsRead(uid: uid, role: role);
  }

  Future<void> deleteNotification(String notificationId) async {
    final uid = _activeUid;
    final role = _boundRole;
    if (uid == null || role == null || notificationId.isEmpty) return;

    final updated =
        state.notifications.where((n) => n.id != notificationId).toList();
    state = state.copyWith(notifications: updated);

    await _notificationService.deleteNotification(
      uid: uid,
      role: role,
      notificationId: notificationId,
    );
  }

  Future<void> syncSmartBagSchedule({
    required bool enabled,
    required String studentName,
    required List<ScheduleItemModel> scheduleItems,
    String? classId,
  }) async {
    final sig =
        '$enabled|$studentName|${classId ?? ''}|${scheduleItems.map((e) => '${e.dayIndex}:${e.courseName}').join(',')}';
    if (sig == _lastSmartBagSignature) return;
    _lastSmartBagSignature = sig;

    await _localService.syncParentSmartBagReminders(
      enabled: enabled,
      studentName: studentName,
      scheduleItems: scheduleItems,
      classId: classId,
    );
  }

  Future<void> syncTeacherLessonSchedule({
    required bool enabled,
    required List<ScheduleItemModel> scheduleItems,
  }) async {
    final sig =
        '$enabled|${scheduleItems.map((e) => '${e.id}:${e.dayIndex}:${e.startTime}').join(',')}';
    if (sig == _lastTeacherLessonSignature) return;
    _lastTeacherLessonSignature = sig;

    await _localService.syncTeacherLessonReminders(
      enabled: enabled,
      scheduleItems: scheduleItems,
    );
  }

  Future<void> unbindAndCleanup() async {
    final uid = _activeUid;
    final role = _boundRole;
    final token = _registeredToken;

    _bindGeneration++;
    _inboxSub?.cancel();
    _tokenRefreshSub?.cancel();
    _inboxSub = null;
    _tokenRefreshSub = null;
    _activeUid = null;
    _boundRole = null;
    _registeredToken = null;
    _initialSnapshotProcessed = false;
    _seenNotificationIds.clear();
    _lastSmartBagSignature = '';
    _lastTeacherLessonSignature = '';

    state = const NotificationState();

    if (uid != null && role != null && token != null && token.isNotEmpty) {
      await _notificationService.unregisterFcmToken(
        uid: uid,
        role: role,
        token: token,
      );
    }
    await _localService.cancelAllScheduled();
  }

  @override
  void dispose() {
    _inboxSub?.cancel();
    _tokenRefreshSub?.cancel();
    super.dispose();
  }
}
