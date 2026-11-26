enum CurriculumNodeStatus {
  completed,
  active,
  locked,
}

class CurriculumProgressModel {
  const CurriculumProgressModel({
    required this.classId,
    required this.courseKey,
    this.currentUnitId,
    this.completedUnitIds = const [],
    this.updatedByUid,
    this.updatedByName,
    required this.updatedAt,
  });

  final String classId;
  final String courseKey;
  final String? currentUnitId;
  final List<String> completedUnitIds;
  final String? updatedByUid;
  final String? updatedByName;
  final DateTime updatedAt;

  CurriculumNodeStatus statusForUnit(String unitId, {bool isFirstUncompleted = false}) {
    if (completedUnitIds.contains(unitId)) {
      return CurriculumNodeStatus.completed;
    }
    if (currentUnitId != null && currentUnitId!.isNotEmpty) {
      return currentUnitId == unitId
          ? CurriculumNodeStatus.active
          : CurriculumNodeStatus.locked;
    }
    if (isFirstUncompleted) {
      return CurriculumNodeStatus.active;
    }
    return CurriculumNodeStatus.locked;
  }

  CurriculumProgressModel copyWith({
    String? classId,
    String? courseKey,
    String? currentUnitId,
    bool clearCurrentUnit = false,
    List<String>? completedUnitIds,
    String? updatedByUid,
    String? updatedByName,
    DateTime? updatedAt,
  }) {
    return CurriculumProgressModel(
      classId: classId ?? this.classId,
      courseKey: courseKey ?? this.courseKey,
      currentUnitId:
          clearCurrentUnit ? null : (currentUnitId ?? this.currentUnitId),
      completedUnitIds: completedUnitIds ?? this.completedUnitIds,
      updatedByUid: updatedByUid ?? this.updatedByUid,
      updatedByName: updatedByName ?? this.updatedByName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'classId': classId,
      'courseKey': courseKey,
      'currentUnitId': currentUnitId,
      'completedUnitIds': completedUnitIds,
      'updatedByUid': updatedByUid,
      'updatedByName': updatedByName,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CurriculumProgressModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    return CurriculumProgressModel(
      classId: map['classId'] as String? ?? '',
      courseKey: docId ?? (map['courseKey'] as String? ?? ''),
      currentUnitId: map['currentUnitId'] as String?,
      completedUnitIds:
          List<String>.from(map['completedUnitIds'] as List? ?? const []),
      updatedByUid: map['updatedByUid'] as String?,
      updatedByName: map['updatedByName'] as String?,
      updatedAt: map['updatedAt'] != null
          ? (DateTime.tryParse(map['updatedAt'] as String) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
