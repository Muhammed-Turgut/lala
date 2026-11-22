enum ScheduleStatus {
  completed,
  active,
  upcoming,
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
}
