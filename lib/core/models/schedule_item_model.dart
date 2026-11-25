enum ScheduleStatus {
  completed,
  active,
  upcoming;

  static ScheduleStatus fromString(String? value) {
    switch (value) {
      case 'completed':
        return ScheduleStatus.completed;
      case 'active':
        return ScheduleStatus.active;
      case 'upcoming':
      default:
        return ScheduleStatus.upcoming;
    }
  }
}

class ScheduleItemModel {
  const ScheduleItemModel({
    required this.id,
    required this.dayIndex,
    required this.startTime,
    required this.endTime,
    required this.courseName,
    required this.topicTitle,
    required this.teacherName,
    required this.classroom,
    this.status = ScheduleStatus.upcoming,
    this.classId,
    this.teacherUid,
    this.className,
    this.studentCount,
  });

  final String id;
  final int dayIndex;
  final String startTime;
  final String endTime;
  final String courseName;
  final String topicTitle;
  final String teacherName;
  final String classroom;
  final ScheduleStatus status;
  final String? classId;
  final String? teacherUid;
  final String? className;
  final int? studentCount;

  ScheduleItemModel copyWith({
    String? id,
    int? dayIndex,
    String? startTime,
    String? endTime,
    String? courseName,
    String? topicTitle,
    String? teacherName,
    String? classroom,
    ScheduleStatus? status,
    String? classId,
    String? teacherUid,
    String? className,
    int? studentCount,
  }) {
    return ScheduleItemModel(
      id: id ?? this.id,
      dayIndex: dayIndex ?? this.dayIndex,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      courseName: courseName ?? this.courseName,
      topicTitle: topicTitle ?? this.topicTitle,
      teacherName: teacherName ?? this.teacherName,
      classroom: classroom ?? this.classroom,
      status: status ?? this.status,
      classId: classId ?? this.classId,
      teacherUid: teacherUid ?? this.teacherUid,
      className: className ?? this.className,
      studentCount: studentCount ?? this.studentCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dayIndex': dayIndex,
      'startTime': startTime,
      'endTime': endTime,
      'courseName': courseName,
      'topicTitle': topicTitle,
      'teacherName': teacherName,
      'classroom': classroom,
      'status': status.name,
      if (classId != null) 'classId': classId,
      if (teacherUid != null) 'teacherUid': teacherUid,
      if (className != null) 'className': className,
      if (studentCount != null) 'studentCount': studentCount,
    };
  }

  factory ScheduleItemModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ScheduleItemModel(
      id: docId ?? (map['id'] as String? ?? ''),
      dayIndex: (map['dayIndex'] as num?)?.toInt() ?? 0,
      startTime: map['startTime'] as String? ?? '',
      endTime: map['endTime'] as String? ?? '',
      courseName: map['courseName'] as String? ?? '',
      topicTitle: map['topicTitle'] as String? ?? '',
      teacherName: map['teacherName'] as String? ?? '',
      classroom: map['classroom'] as String? ?? '',
      status: ScheduleStatus.fromString(map['status'] as String?),
      classId: map['classId'] as String?,
      teacherUid: map['teacherUid'] as String?,
      className: map['className'] as String?,
      studentCount: (map['studentCount'] as num?)?.toInt(),
    );
  }
}
