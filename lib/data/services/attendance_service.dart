import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/data/repositories/attendance_repository.dart';

class AttendanceService {
  const AttendanceService(this._repository);

  final AttendanceRepository _repository;

  Future<List<AttendanceRecordModel>> getAttendance({
    required String classId,
    required String date,
  }) {
    return _repository.getAttendance(classId: classId, date: date);
  }

  Stream<List<AttendanceRecordModel>> streamAttendance({
    required String classId,
    required String date,
  }) {
    return _repository.streamAttendance(classId: classId, date: date);
  }

  Stream<AttendanceRecordModel?> streamStudentAttendanceOnDate({
    required String classId,
    required String date,
    required String studentId,
  }) {
    return _repository.streamStudentAttendanceOnDate(
      classId: classId,
      date: date,
      studentId: studentId,
    );
  }

  Future<List<AttendanceRecordModel>> getRecentStudentAttendanceForClass({
    required String classId,
    required String studentId,
    int days = 7,
  }) {
    return _repository.getRecentStudentAttendanceForClass(
      classId: classId,
      studentId: studentId,
      days: days,
    );
  }

  Future<void> saveAttendance({
    required String classId,
    required String date,
    required List<AttendanceRecordModel> records,
  }) {
    return _repository.saveAttendanceRecords(
      classId: classId,
      date: date,
      records: records,
    );
  }

  Future<List<AttendanceRecordModel>> getStudentAttendanceHistory(
    String studentId,
  ) {
    return _repository.getStudentAttendance(studentId: studentId);
  }

  Stream<List<AttendanceRecordModel>> streamStudentAttendanceHistory(
    String studentId,
  ) {
    return _repository.streamStudentAttendance(studentId: studentId);
  }
}
