class ClassHomeworkModel {
  const ClassHomeworkModel({
    required this.id,
    required this.courseName,
    required this.description,
    required this.dueDate,
    this.isCompleted = false,
  });

  final String id;
  final String courseName;
  final String description;
  final String dueDate;
  final bool isCompleted;
}
