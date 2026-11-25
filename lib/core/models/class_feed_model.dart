class ClassFeedModel {
  const ClassFeedModel({
    required this.id,
    required this.title,
    required this.content,
    required this.teacherName,
    required this.teacherBranch,
    required this.date,
    this.attachmentImage,
    this.category,
    this.eventDate,
    this.commentCount = 0,
    this.classId,
    this.teacherUid,
    this.createdAt,
  });

  final String id;
  final String title;
  final String content;
  final String teacherName;
  final String teacherBranch;
  final String date;
  final String? attachmentImage;
  final String? category;
  final String? eventDate;
  final int commentCount;
  final String? classId;
  final String? teacherUid;
  final DateTime? createdAt;

  ClassFeedModel copyWith({
    String? id,
    String? title,
    String? content,
    String? teacherName,
    String? teacherBranch,
    String? date,
    String? attachmentImage,
    String? category,
    String? eventDate,
    int? commentCount,
    String? classId,
    String? teacherUid,
    DateTime? createdAt,
  }) {
    return ClassFeedModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      teacherName: teacherName ?? this.teacherName,
      teacherBranch: teacherBranch ?? this.teacherBranch,
      date: date ?? this.date,
      attachmentImage: attachmentImage ?? this.attachmentImage,
      category: category ?? this.category,
      eventDate: eventDate ?? this.eventDate,
      commentCount: commentCount ?? this.commentCount,
      classId: classId ?? this.classId,
      teacherUid: teacherUid ?? this.teacherUid,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'teacherName': teacherName,
      'teacherBranch': teacherBranch,
      'date': date,
      'attachmentImage': attachmentImage,
      'category': category,
      'eventDate': eventDate,
      'commentCount': commentCount,
      if (classId != null) 'classId': classId,
      if (teacherUid != null) 'teacherUid': teacherUid,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory ClassFeedModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ClassFeedModel(
      id: docId ?? (map['id'] as String? ?? ''),
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      teacherName: map['teacherName'] as String? ?? '',
      teacherBranch: map['teacherBranch'] as String? ?? '',
      date: map['date'] as String? ?? '',
      attachmentImage: map['attachmentImage'] as String?,
      category: map['category'] as String?,
      eventDate: map['eventDate'] as String?,
      commentCount: (map['commentCount'] as num?)?.toInt() ?? 0,
      classId: map['classId'] as String?,
      teacherUid: map['teacherUid'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
