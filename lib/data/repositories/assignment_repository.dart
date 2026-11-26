import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/class_join_request_model.dart';
import 'package:lala/core/models/course_assignment_model.dart';

abstract interface class AssignmentRepository {
  Stream<List<CourseAssignmentModel>> streamAssignments(String classId);
  Future<List<CourseAssignmentModel>> getAssignments(String classId);
  Future<void> saveAssignment(CourseAssignmentModel assignment);
  Future<void> batchSaveAssignments(
    String classId,
    List<CourseAssignmentModel> assignments,
  );
  Future<void> deleteAssignment({
    required String classId,
    required String courseKey,
  });

  Stream<List<ClassJoinRequestModel>> streamJoinRequests(String classId);
  Future<void> createJoinRequest(ClassJoinRequestModel request);
  Future<void> resolveJoinRequest({
    required ClassJoinRequestModel request,
    required JoinRequestStatus decision,
    required String resolvedByUid,
  });
}

class FirebaseAssignmentRepository implements AssignmentRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseAssignmentRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _assignmentsRef(String classId) =>
      _firestore.collection('classes').doc(classId).collection('assignments');

  CollectionReference<Map<String, dynamic>> _joinRequestsRef(String classId) =>
      _firestore.collection('classes').doc(classId).collection('joinRequests');

  @override
  Stream<List<CourseAssignmentModel>> streamAssignments(String classId) {
    return _assignmentsRef(classId).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => CourseAssignmentModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) {
        if (a.isCustom != b.isCustom) return a.isCustom ? 1 : -1;
        return a.createdAt.compareTo(b.createdAt);
      });
      return list;
    });
  }

  @override
  Future<List<CourseAssignmentModel>> getAssignments(String classId) async {
    try {
      final snapshot =
          await _assignmentsRef(classId).get().timeout(_requestTimeout);
      final list = snapshot.docs
          .map((doc) => CourseAssignmentModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) {
        if (a.isCustom != b.isCustom) return a.isCustom ? 1 : -1;
        return a.createdAt.compareTo(b.createdAt);
      });
      return list;
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> saveAssignment(CourseAssignmentModel assignment) async {
    try {
      final docId = assignment.courseKey.isNotEmpty
          ? assignment.courseKey
          : assignment.id;
      final saved = assignment.copyWith(id: docId, courseKey: docId);
      await _assignmentsRef(assignment.classId)
          .doc(docId)
          .set(saved.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);

      if (saved.teacherUid != null && saved.teacherUid!.isNotEmpty) {
        await _firestore.collection('classes').doc(assignment.classId).set(
          {
            'teacherUids': FieldValue.arrayUnion([saved.teacherUid]),
          },
          SetOptions(merge: true),
        ).timeout(_requestTimeout);

        await _firestore.collection('teachers').doc(saved.teacherUid).set(
          {
            'classIds': FieldValue.arrayUnion([assignment.classId]),
          },
          SetOptions(merge: true),
        ).timeout(_requestTimeout);
      }
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> batchSaveAssignments(
    String classId,
    List<CourseAssignmentModel> assignments,
  ) async {
    if (assignments.isEmpty) return;
    try {
      final batch = _firestore.batch();
      final col = _assignmentsRef(classId);
      for (final a in assignments) {
        final docId = a.courseKey.isNotEmpty ? a.courseKey : a.id;
        batch.set(
          col.doc(docId),
          a.copyWith(id: docId, classId: classId, courseKey: docId).toMap(),
          SetOptions(merge: true),
        );
      }
      await batch.commit().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> deleteAssignment({
    required String classId,
    required String courseKey,
  }) async {
    try {
      await _assignmentsRef(classId)
          .doc(courseKey)
          .delete()
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<ClassJoinRequestModel>> streamJoinRequests(String classId) {
    return _joinRequestsRef(classId).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => ClassJoinRequestModel.fromMap(doc.data(), doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  @override
  Future<void> createJoinRequest(ClassJoinRequestModel request) async {
    try {
      final docId = '${request.teacherUid}_${request.courseKey}';
      final saved = request.copyWith(
        id: docId,
        status: JoinRequestStatus.pending,
      );
      await _joinRequestsRef(request.classId)
          .doc(docId)
          .set(saved.toMap(), SetOptions(merge: true))
          .timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<void> resolveJoinRequest({
    required ClassJoinRequestModel request,
    required JoinRequestStatus decision,
    required String resolvedByUid,
  }) async {
    try {
      final now = DateTime.now();
      final batch = _firestore.batch();

      final reqRef = _joinRequestsRef(request.classId).doc(request.id);
      batch.set(
        reqRef,
        request
            .copyWith(
              status: decision,
              resolvedAt: now,
              resolvedByUid: resolvedByUid,
            )
            .toMap(),
        SetOptions(merge: true),
      );

      if (decision == JoinRequestStatus.approved) {
        final assignRef =
            _assignmentsRef(request.classId).doc(request.courseKey);
        batch.set(
          assignRef,
          {
            'id': request.courseKey,
            'classId': request.classId,
            'courseKey': request.courseKey,
            'displayName': request.courseDisplayName,
            'teacherUid': request.teacherUid,
            'teacherName': request.teacherName,
            'assignedByUid': resolvedByUid,
            'updatedAt': now.toIso8601String(),
          },
          SetOptions(merge: true),
        );

        final classRef =
            _firestore.collection('classes').doc(request.classId);
        batch.set(
          classRef,
          {
            'teacherUids': FieldValue.arrayUnion([request.teacherUid]),
          },
          SetOptions(merge: true),
        );

        final teacherRef =
            _firestore.collection('teachers').doc(request.teacherUid);
        batch.set(
          teacherRef,
          {
            'classIds': FieldValue.arrayUnion([request.classId]),
          },
          SetOptions(merge: true),
        );
      }

      await batch.commit().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }
}
