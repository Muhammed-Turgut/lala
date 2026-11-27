import 'dart:convert';

enum NotificationRecipientRole {
  parent,
  teacher;

  String get collectionName =>
      this == NotificationRecipientRole.parent ? 'parents' : 'teachers';

  static NotificationRecipientRole fromString(String? value) {
    if (value == 'teacher') return NotificationRecipientRole.teacher;
    return NotificationRecipientRole.parent;
  }
}

enum AppNotificationType {
  attendanceAbsent,
  attendanceExcused,
  attendancePresent,
  announcement,
  homeworkAssigned,
  homeworkCompleted,
  curriculumCompleted,
  chatMessage,
  teacherJoinRequest,
  teacherJoinApproved,
  smartBagReminder,
  lessonReminder;

  static AppNotificationType fromString(String? value) {
    for (final item in AppNotificationType.values) {
      if (item.name == value) return item;
    }
    return AppNotificationType.announcement;
  }

  bool get isAttendance =>
      this == attendanceAbsent ||
      this == attendanceExcused ||
      this == attendancePresent;

  bool get isCriticalAttendance => this == attendanceAbsent;
}

class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.recipientUid,
    required this.recipientRole,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.classId,
    this.className,
    this.studentId,
    this.studentName,
    this.targetEntityId,
    this.senderUid,
    this.senderName,
  });

  final String id;
  final String recipientUid;
  final NotificationRecipientRole recipientRole;
  final AppNotificationType type;
  final String title;
  final String body;
  final bool isRead;
  final String? classId;
  final String? className;
  final String? studentId;
  final String? studentName;
  final String? targetEntityId;
  final String? senderUid;
  final String? senderName;
  final DateTime createdAt;

  AppNotificationModel copyWith({
    String? id,
    String? recipientUid,
    NotificationRecipientRole? recipientRole,
    AppNotificationType? type,
    String? title,
    String? body,
    bool? isRead,
    String? classId,
    String? className,
    String? studentId,
    String? studentName,
    String? targetEntityId,
    String? senderUid,
    String? senderName,
    DateTime? createdAt,
  }) {
    return AppNotificationModel(
      id: id ?? this.id,
      recipientUid: recipientUid ?? this.recipientUid,
      recipientRole: recipientRole ?? this.recipientRole,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      targetEntityId: targetEntityId ?? this.targetEntityId,
      senderUid: senderUid ?? this.senderUid,
      senderName: senderName ?? this.senderName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipientUid': recipientUid,
      'recipientRole': recipientRole.name,
      'type': type.name,
      'title': title,
      'body': body,
      'isRead': isRead,
      if (classId != null) 'classId': classId,
      if (className != null) 'className': className,
      if (studentId != null) 'studentId': studentId,
      if (studentName != null) 'studentName': studentName,
      if (targetEntityId != null) 'targetEntityId': targetEntityId,
      if (senderUid != null) 'senderUid': senderUid,
      if (senderName != null) 'senderName': senderName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppNotificationModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    return AppNotificationModel(
      id: docId ?? (map['id'] as String? ?? ''),
      recipientUid: map['recipientUid'] as String? ?? '',
      recipientRole: NotificationRecipientRole.fromString(
        map['recipientRole'] as String?,
      ),
      type: AppNotificationType.fromString(map['type'] as String?),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      isRead: map['isRead'] as bool? ?? false,
      classId: map['classId'] as String?,
      className: map['className'] as String?,
      studentId: map['studentId'] as String?,
      studentName: map['studentName'] as String?,
      targetEntityId: map['targetEntityId'] as String?,
      senderUid: map['senderUid'] as String?,
      senderName: map['senderName'] as String?,
      createdAt: map['createdAt'] != null
          ? (DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  String toPayloadJson() => jsonEncode(toMap());

  static AppNotificationModel? tryParsePayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return AppNotificationModel.fromMap(decoded);
      }
    } catch (_) {}
    return null;
  }
}
