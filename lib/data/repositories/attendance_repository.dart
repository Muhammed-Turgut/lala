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
  Stream<AttendanceRecordModel?> streamStudentAttendanceOnDate({
    required String classId,
    required String date,
    required String studentId,
  });
  Future<List<AttendanceRecordModel>> getRecentStudentAttendanceForClass({
    required String classId,
    required String studentId,
    int days = 7,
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
  Stream<AttendanceRecordModel?> streamStudentAttendanceOnDate({
    required String classId,
    required String date,
    required String studentId,
  }) {
    return _attendanceRecordsRef(classId, date)
        .doc(studentId)
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return AttendanceRecordModel.fromMap(doc.data()!, doc.id);
    });
  }

  @override
  Future<List<AttendanceRecordModel>> getRecentStudentAttendanceForClass({
    required String classId,
    required String studentId,
    int days = 7,
  }) async {
    if (classId.isEmpty || studentId.isEmpty) return const [];
    try {
      final now = DateTime.now();
      final dates = List.generate(days, (index) {
        final d = now.subtract(Duration(days: index));
        return '${d.year.toString().padLeft(4, '0')}-'
            '${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';
      });

      final snapshots = await Future.wait(
        dates.map(
          (dateStr) => _attendanceRecordsRef(classId, dateStr)
              .doc(studentId)
              .get()
              .timeout(_requestTimeout),
        ),
      );

      final results = <AttendanceRecordModel>[];
      for (final doc in snapshots) {
        if (doc.exists && doc.data() != null) {
          results.add(AttendanceRecordModel.fromMap(doc.data()!, doc.id));
        }
      }
      results.sort((a, b) => b.date.compareTo(a.date));
      return results;
    } on FirebaseException {
      rethrow;
    } on TimeoutException {
      throw const AppException(AppError.requestTimeout);
    }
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
    return const [];
  }

  @override
  Stream<List<AttendanceRecordModel>> streamStudentAttendance({
    required String studentId,
  }) {
    return Stream.value(const []);
  }
}
