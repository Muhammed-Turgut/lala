class CurriculumUnitModel {
  const CurriculumUnitModel({
    required this.id,
    required this.classId,
    required this.courseKey,
    required this.order,
    required this.title,
    this.description,
    this.isChestUnit = false,
    this.stars = 3,
    this.updatedByUid,
    this.updatedByName,
    required this.updatedAt,
  });

  final String id;
  final String classId;
  final String courseKey;
  final int order;
  final String title;
  final String? description;
  final bool isChestUnit;
  final int stars;
  final String? updatedByUid;
  final String? updatedByName;
  final DateTime updatedAt;

  CurriculumUnitModel copyWith({
    String? id,
    String? classId,
    String? courseKey,
    int? order,
    String? title,
    String? description,
    bool? isChestUnit,
    int? stars,
    String? updatedByUid,
    String? updatedByName,
    DateTime? updatedAt,
  }) {
    return CurriculumUnitModel(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      courseKey: courseKey ?? this.courseKey,
      order: order ?? this.order,
      title: title ?? this.title,
      description: description ?? this.description,
      isChestUnit: isChestUnit ?? this.isChestUnit,
      stars: stars ?? this.stars,
      updatedByUid: updatedByUid ?? this.updatedByUid,
      updatedByName: updatedByName ?? this.updatedByName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'classId': classId,
      'courseKey': courseKey,
      'order': order,
      'title': title,
      'description': description,
      'isChestUnit': isChestUnit,
      'stars': stars,
      'updatedByUid': updatedByUid,
      'updatedByName': updatedByName,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CurriculumUnitModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    return CurriculumUnitModel(
      id: docId ?? (map['id'] as String? ?? ''),
      classId: map['classId'] as String? ?? '',
      courseKey: map['courseKey'] as String? ?? '',
      order: (map['order'] as num?)?.toInt() ?? 0,
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      isChestUnit: map['isChestUnit'] as bool? ?? false,
      stars: (map['stars'] as num?)?.toInt() ?? 3,
      updatedByUid: map['updatedByUid'] as String?,
      updatedByName: map['updatedByName'] as String?,
      updatedAt: map['updatedAt'] != null
          ? (DateTime.tryParse(map['updatedAt'] as String) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
