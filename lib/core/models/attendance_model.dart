enum AttendanceStatus {
  present,
  absent,
  excused;

  static AttendanceStatus fromString(String? value) {
    switch (value) {
      case 'absent':
        return AttendanceStatus.absent;
      case 'excused':
        return AttendanceStatus.excused;
      case 'present':
      default:
        return AttendanceStatus.present;
    }
  }
}

class AttendanceRecordModel {
  const AttendanceRecordModel({
    required this.id,
    required this.classId,
    required this.studentId,
    required this.studentName,
    required this.date,
    required this.courseName,
    required this.time,
    this.status = AttendanceStatus.present,
    this.teacherUid,
    this.createdAt,
  });

  final String id;
  final String classId;
  final String studentId;
  final String studentName;
  final String date; // YYYY-MM-DD
  final String courseName;
  final String time;
  final AttendanceStatus status;
  final String? teacherUid;
  final DateTime? createdAt;

  AttendanceRecordModel copyWith({
    String? id,
    String? classId,
    String? studentId,
    String? studentName,
    String? date,
    String? courseName,
    String? time,
    AttendanceStatus? status,
    String? teacherUid,
    DateTime? createdAt,
  }) {
    return AttendanceRecordModel(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      date: date ?? this.date,
      courseName: courseName ?? this.courseName,
      time: time ?? this.time,
      status: status ?? this.status,
      teacherUid: teacherUid ?? this.teacherUid,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'classId': classId,
      'studentId': studentId,
      'studentName': studentName,
      'date': date,
      'courseName': courseName,
      'time': time,
      'status': status.name,
      if (teacherUid != null) 'teacherUid': teacherUid,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory AttendanceRecordModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    return AttendanceRecordModel(
      id: docId ?? (map['id'] as String? ?? ''),
      classId: map['classId'] as String? ?? '',
      studentId: map['studentId'] as String? ?? '',
      studentName: map['studentName'] as String? ?? '',
      date: map['date'] as String? ?? '',
      courseName: map['courseName'] as String? ?? '',
      time: map['time'] as String? ?? '',
      status: AttendanceStatus.fromString(map['status'] as String?),
      teacherUid: map['teacherUid'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
