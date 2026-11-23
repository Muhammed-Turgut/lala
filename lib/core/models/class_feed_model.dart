class ClassFeedModel {
  const ClassFeedModel({
    required this.id,
    required this.title,
    required this.content,
    required this.teacherName,
    required this.teacherBranch,
    required this.date,
    this.attachmentImage,
    this.commentCount = 0,
  });

  final String id;
  final String title;
  final String content;
  final String teacherName;
  final String teacherBranch;
  final String date;
  final String? attachmentImage;
  final int commentCount;
}
