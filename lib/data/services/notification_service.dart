import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/data/repositories/notification_repository.dart';

class NotificationService {
  const NotificationService(this._repository);

  final NotificationRepository _repository;

  Stream<List<AppNotificationModel>> streamNotifications({
    required String uid,
    required NotificationRecipientRole role,
    int limit = 60,
  }) {
    return _repository.streamNotifications(uid: uid, role: role, limit: limit);
  }

  Future<void> sendNotification(AppNotificationModel notification) {
    return _repository.sendNotification(notification);
  }

  Future<void> sendNotificationsBatch(
    List<AppNotificationModel> notifications,
  ) {
    return _repository.sendNotificationsBatch(notifications);
  }

  Future<void> sendToClassParents({
    required String classId,
    required AppNotificationType type,
    required String title,
    required String body,
    String? className,
    String? targetEntityId,
    String? senderUid,
    String? senderName,
  }) {
    return _repository.sendToClassParents(
      classId: classId,
      type: type,
      title: title,
      body: body,
      className: className,
      targetEntityId: targetEntityId,
      senderUid: senderUid,
      senderName: senderName,
    );
  }

  Future<int> sendAttendanceAlertsToParents({
    required String classId,
    String? className,
    required List<AttendanceRecordModel> records,
    String? senderUid,
    String? senderName,
  }) {
    return _repository.sendAttendanceAlertsToParents(
      classId: classId,
      className: className,
      records: records,
      senderUid: senderUid,
      senderName: senderName,
    );
  }

  Future<void> markAsRead({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  }) {
    return _repository.markAsRead(
      uid: uid,
      role: role,
      notificationId: notificationId,
    );
  }

  Future<void> markAllAsRead({
    required String uid,
    required NotificationRecipientRole role,
  }) {
    return _repository.markAllAsRead(uid: uid, role: role);
  }

  Future<void> deleteNotification({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  }) {
    return _repository.deleteNotification(
      uid: uid,
      role: role,
      notificationId: notificationId,
    );
  }

  Future<void> registerFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  }) {
    return _repository.registerFcmToken(uid: uid, role: role, token: token);
  }

  Future<void> unregisterFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  }) {
    return _repository.unregisterFcmToken(uid: uid, role: role, token: token);
  }
}
