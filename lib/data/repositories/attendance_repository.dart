import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/app_exception.dart';
import 'package:lala/core/models/attendance_model.dart';

abstract interface class AttendanceRepository {
  Future<List<AttendanceRecordModel>> getAttendance({
    required String classId,
    required String date,
  });
  Stream<List<AttendanceRecordModel>> streamAttendance({
    required String classId,
    required String date,
  });
  Future<void> saveAttendanceRecords({
    required String classId,
    required String date,
    required List<AttendanceRecordModel> records,
  });
  Future<List<AttendanceRecordModel>> getStudentAttendance({
    required String studentId,
  });
  Stream<List<AttendanceRecordModel>> streamStudentAttendance({
    required String studentId,
  });
}

class FirebaseAttendanceRepository implements AttendanceRepository {
  static const _requestTimeout = Duration(seconds: 15);

  FirebaseAttendanceRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _attendanceRecordsRef(
    String classId,
    String date,
  ) =>
      _firestore
          .collection('classes')
          .doc(classId)
          .collection('attendance')
          .doc(date)
          .collection('records');

  @override
  Future<List<AttendanceRecordModel>> getAttendance({
    required String classId,
    required String date,
  }) async {
    try {
      final snapshot = await _attendanceRecordsRef(classId, date)
          .get()
          .timeout(_requestTimeout);
      return snapshot.docs
          .map((doc) => AttendanceRecordModel.fromMap(doc.data(), doc.id))
          .toList();
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<AttendanceRecordModel>> streamAttendance({
    required String classId,
    required String date,
  }) {
    return _attendanceRecordsRef(classId, date)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AttendanceRecordModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<void> saveAttendanceRecords({
    required String classId,
    required String date,
    required List<AttendanceRecordModel> records,
  }) async {
    try {
      final batch = _firestore.batch();
      final dayDocRef = _firestore
          .collection('classes')
          .doc(classId)
          .collection('attendance')
          .doc(date);

      // Meta info for the date
      batch.set(
        dayDocRef,
        {
          'date': date,
          'updatedAt': DateTime.now().toIso8601String(),
          'totalStudents': records.length,
        },
        SetOptions(merge: true),
      );

      final recordsRef = dayDocRef.collection('records');
      for (final record in records) {
        final docRef = recordsRef.doc(record.studentId);
        batch.set(docRef, record.toMap(), SetOptions(merge: true));
      }

      await batch.commit().timeout(_requestTimeout);
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Future<List<AttendanceRecordModel>> getStudentAttendance({
    required String studentId,
  }) async {
    try {
      final snapshot = await _firestore
          .collectionGroup('records')
          .where('studentId', isEqualTo: studentId)
          .orderBy('date', descending: true)
          .get()
          .timeout(_requestTimeout);
      return snapshot.docs
          .map((doc) => AttendanceRecordModel.fromMap(doc.data(), doc.id))
          .toList();
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
  }

  @override
  Stream<List<AttendanceRecordModel>> streamStudentAttendance({
    required String studentId,
  }) {
    return _firestore
        .collectionGroup('records')
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => AttendanceRecordModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => b.date.compareTo(a.date));
          return list;
        });
  }
}
