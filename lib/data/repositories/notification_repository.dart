import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/core/models/student_model.dart';

abstract interface class NotificationRepository {
  Stream<List<AppNotificationModel>> streamNotifications({
    required String uid,
    required NotificationRecipientRole role,
    int limit = 60,
  });

  Future<void> sendNotification(AppNotificationModel notification);

  Future<void> sendNotificationsBatch(List<AppNotificationModel> notifications);

  Future<void> sendToClassParents({
    required String classId,
    required AppNotificationType type,
    required String title,
    required String body,
    String? className,
    String? targetEntityId,
    String? senderUid,
    String? senderName,
  });

  Future<int> sendAttendanceAlertsToParents({
    required String classId,
    String? className,
    required List<AttendanceRecordModel> records,
    String? senderUid,
    String? senderName,
  });

  Future<void> markAsRead({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  });

  Future<void> markAllAsRead({
    required String uid,
    required NotificationRecipientRole role,
  });

  Future<void> deleteNotification({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  });

  Future<void> registerFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  });

  Future<void> unregisterFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  });
}

class FirebaseNotificationRepository implements NotificationRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseNotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _inboxRef(
    String uid,
    NotificationRecipientRole role,
  ) =>
      _firestore
          .collection(role.collectionName)
          .doc(uid)
          .collection('notifications');

  @override
  Stream<List<AppNotificationModel>> streamNotifications({
    required String uid,
    required NotificationRecipientRole role,
    int limit = 60,
  }) {
    if (uid.isEmpty) return Stream.value(const []);
    return _inboxRef(uid, role)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppNotificationModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  @override
  Future<void> sendNotification(AppNotificationModel notification) async {
    if (notification.recipientUid.isEmpty) return;
    try {
      final ref = notification.id.isNotEmpty
          ? _inboxRef(notification.recipientUid, notification.recipientRole)
              .doc(notification.id)
          : _inboxRef(notification.recipientUid, notification.recipientRole)
              .doc();
      final saved = notification.copyWith(id: ref.id);
      await ref
          .set(saved.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> sendNotificationsBatch(
    List<AppNotificationModel> notifications,
  ) async {
    final valid =
        notifications.where((n) => n.recipientUid.trim().isNotEmpty).toList();
    if (valid.isEmpty) return;

    try {
      for (var i = 0; i < valid.length; i += 400) {
        final end = (i + 400 < valid.length) ? i + 400 : valid.length;
        final chunk = valid.sublist(i, end);
        final batch = _firestore.batch();

        for (final n in chunk) {
          final docRef = n.id.isNotEmpty
              ? _inboxRef(n.recipientUid, n.recipientRole).doc(n.id)
              : _inboxRef(n.recipientUid, n.recipientRole).doc();
          final saved = n.copyWith(id: docRef.id);
          batch.set(docRef, saved.toMap(), SetOptions(merge: true));
        }

        await batch.commit().timeout(_requestTimeout);
      }
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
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
  }) async {
    if (classId.isEmpty) return;
    try {
      String? resolvedClassName = className;
      if (resolvedClassName == null || resolvedClassName.isEmpty) {
        final classSnap = await _firestore
            .collection('classes')
            .doc(classId)
            .get()
            .timeout(_requestTimeout);
        resolvedClassName = classSnap.data()?['name'] as String?;
      }

      final studentsSnap = await _firestore
          .collection('classes')
          .doc(classId)
          .collection('students')
          .get()
          .timeout(_requestTimeout);

      final now = DateTime.now();
      final outgoing = <AppNotificationModel>[];
      final notifiedPairs = <String>{};

      for (final doc in studentsSnap.docs) {
        final student = StudentModel.fromMap(doc.data(), doc.id);
        final parentUidsSet = <String>{};
        for (final pUid in student.parentUids) {
          if (pUid.trim().isNotEmpty) parentUidsSet.add(pUid.trim());
        }

        try {
          final parentDocsSnap = await _firestore
              .collection('parents')
              .where('childUids', arrayContains: student.uid)
              .get()
              .timeout(_requestTimeout);
          for (final pDoc in parentDocsSnap.docs) {
            parentUidsSet.add(pDoc.id);
          }
        } catch (_) {}

        for (final parentUid in parentUidsSet) {
          final dedupKey = '$parentUid|${student.uid}';
          if (notifiedPairs.contains(dedupKey)) continue;
          notifiedPairs.add(dedupKey);

          outgoing.add(
            AppNotificationModel(
              id: '',
              recipientUid: parentUid,
              recipientRole: NotificationRecipientRole.parent,
              type: type,
              title: title,
              body: body,
              classId: classId,
              className: resolvedClassName,
              studentId: student.uid,
              studentName: student.fullName,
              targetEntityId: targetEntityId,
              senderUid: senderUid,
              senderName: senderName,
              createdAt: now,
            ),
          );
        }
      }

      await sendNotificationsBatch(outgoing);
    } catch (e) {
      debugPrint('sendToClassParents error: $e');
    }
  }

  @override
  Future<int> sendAttendanceAlertsToParents({
    required String classId,
    String? className,
    required List<AttendanceRecordModel> records,
    String? senderUid,
    String? senderName,
  }) async {
    if (classId.isEmpty || records.isEmpty) return 0;

    final alertRecords = records
        .where(
          (r) =>
              r.status == AttendanceStatus.absent ||
              r.status == AttendanceStatus.excused,
        )
        .toList();
    if (alertRecords.isEmpty) return 0;

    try {
      final studentsSnap = await _firestore
          .collection('classes')
          .doc(classId)
          .collection('students')
          .get()
          .timeout(_requestTimeout);

      final parentsByStudentId = <String, List<String>>{};
      for (final doc in studentsSnap.docs) {
        final st = StudentModel.fromMap(doc.data(), doc.id);
        parentsByStudentId[st.uid] = st.parentUids;
      }

      final now = DateTime.now();
      final outgoing = <AppNotificationModel>[];
      var alertedStudentCount = 0;

      for (final record in alertRecords) {
        final parentUidsSet = <String>{};

        final directParentUids =
            parentsByStudentId[record.studentId] ?? const <String>[];
        for (final pUid in directParentUids) {
          if (pUid.trim().isNotEmpty) parentUidsSet.add(pUid.trim());
        }

        try {
          final parentDocsSnap = await _firestore
              .collection('parents')
              .where('childUids', arrayContains: record.studentId)
              .get()
              .timeout(_requestTimeout);
          for (final pDoc in parentDocsSnap.docs) {
            parentUidsSet.add(pDoc.id);
          }
        } catch (e) {
          debugPrint('Parent lookup error: $e');
        }

        if (parentUidsSet.isEmpty) continue;
        alertedStudentCount++;

        final isAbsent = record.status == AttendanceStatus.absent;
        final title = isAbsent
            ? '${record.studentName} · Devamsızlık Uyarısı'
            : '${record.studentName} · İzinli Yoklama Kaydı';
        final body = isAbsent
            ? '${record.studentName}, bugün ${record.time} (${record.courseName}) yoklamasında YOK olarak kaydedildi.'
            : '${record.studentName}, bugün ${record.time} (${record.courseName}) yoklamasında İZİNLİ olarak kaydedildi.';

        for (final parentUid in parentUidsSet) {
          outgoing.add(
            AppNotificationModel(
              id: '',
              recipientUid: parentUid,
              recipientRole: NotificationRecipientRole.parent,
              type: isAbsent
                  ? AppNotificationType.attendanceAbsent
                  : AppNotificationType.attendanceExcused,
              title: title,
              body: body,
              classId: classId,
              className: className,
              studentId: record.studentId,
              studentName: record.studentName,
              targetEntityId: record.date,
              senderUid: senderUid,
              senderName: senderName,
              createdAt: now,
            ),
          );
        }
      }

      await sendNotificationsBatch(outgoing);
      return alertedStudentCount;
    } catch (e) {
      debugPrint('sendAttendanceAlertsToParents error: $e');
      return 0;
    }
  }

  @override
  Future<void> markAsRead({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  }) async {
    if (uid.isEmpty || notificationId.isEmpty) return;
    try {
      await _inboxRef(uid, role)
          .doc(notificationId)
          .set({'isRead': true}, SetOptions(merge: true))
          .timeout(_requestTimeout);
    } catch (e) {
      debugPrint('markAsRead error: $e');
    }
  }

  @override
  Future<void> markAllAsRead({
    required String uid,
    required NotificationRecipientRole role,
  }) async {
    if (uid.isEmpty) return;
    try {
      final unreadSnap = await _inboxRef(uid, role)
          .where('isRead', isEqualTo: false)
          .limit(200)
          .get()
          .timeout(_requestTimeout);
      if (unreadSnap.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in unreadSnap.docs) {
        batch.set(doc.reference, {'isRead': true}, SetOptions(merge: true));
      }
      await batch.commit().timeout(_requestTimeout);
    } catch (e) {
      debugPrint('markAllAsRead error: $e');
    }
  }

  @override
  Future<void> deleteNotification({
    required String uid,
    required NotificationRecipientRole role,
    required String notificationId,
  }) async {
    if (uid.isEmpty || notificationId.isEmpty) return;
    try {
      await _inboxRef(uid, role)
          .doc(notificationId)
          .delete()
          .timeout(_requestTimeout);
    } catch (e) {
      debugPrint('deleteNotification error: $e');
    }
  }

  @override
  Future<void> registerFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  }) async {
    if (uid.isEmpty || token.trim().isEmpty) return;
    try {
      await _firestore.collection(role.collectionName).doc(uid).set({
        'uid': uid,
        'fcmTokens': FieldValue.arrayUnion([token.trim()]),
      }, SetOptions(merge: true)).timeout(_requestTimeout);
    } catch (e) {
      debugPrint('registerFcmToken error: $e');
    }
  }

  @override
  Future<void> unregisterFcmToken({
    required String uid,
    required NotificationRecipientRole role,
    required String token,
  }) async {
    if (uid.isEmpty || token.trim().isEmpty) return;
    try {
      await _firestore.collection(role.collectionName).doc(uid).update({
        'fcmTokens': FieldValue.arrayRemove([token.trim()]),
      }).timeout(_requestTimeout);
    } catch (e) {
      debugPrint('unregisterFcmToken error: $e');
    }
  }
}
