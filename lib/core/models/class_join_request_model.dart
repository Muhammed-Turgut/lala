enum JoinRequestStatus {
  pending,
  approved,
  rejected;

  String get key => name;

  static JoinRequestStatus fromKey(String? raw) {
    switch (raw) {
      case 'approved':
        return JoinRequestStatus.approved;
      case 'rejected':
        return JoinRequestStatus.rejected;
      default:
        return JoinRequestStatus.pending;
    }
  }
}

class ClassJoinRequestModel {
  const ClassJoinRequestModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.teacherUid,
    required this.teacherName,
    required this.courseKey,
    required this.courseDisplayName,
    this.status = JoinRequestStatus.pending,
    required this.createdAt,
    this.resolvedAt,
    this.resolvedByUid,
  });

  final String id;
  final String classId;
  final String className;
  final String teacherUid;
  final String teacherName;
  final String courseKey;
  final String courseDisplayName;
  final JoinRequestStatus status;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final String? resolvedByUid;

  bool get isPending => status == JoinRequestStatus.pending;

  ClassJoinRequestModel copyWith({
    String? id,
    String? classId,
    String? className,
    String? teacherUid,
    String? teacherName,
    String? courseKey,
    String? courseDisplayName,
    JoinRequestStatus? status,
    DateTime? createdAt,
    DateTime? resolvedAt,
    String? resolvedByUid,
  }) {
    return ClassJoinRequestModel(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      teacherUid: teacherUid ?? this.teacherUid,
      teacherName: teacherName ?? this.teacherName,
      courseKey: courseKey ?? this.courseKey,
      courseDisplayName: courseDisplayName ?? this.courseDisplayName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolvedByUid: resolvedByUid ?? this.resolvedByUid,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'classId': classId,
      'className': className,
      'teacherUid': teacherUid,
      'teacherName': teacherName,
      'courseKey': courseKey,
      'courseDisplayName': courseDisplayName,
      'status': status.key,
      'createdAt': createdAt.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
      'resolvedByUid': resolvedByUid,
    };
  }

  factory ClassJoinRequestModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    final now = DateTime.now();
    return ClassJoinRequestModel(
      id: docId ?? (map['id'] as String? ?? ''),
      classId: map['classId'] as String? ?? '',
      className: map['className'] as String? ?? '',
      teacherUid: map['teacherUid'] as String? ?? '',
      teacherName: map['teacherName'] as String? ?? '',
      courseKey: map['courseKey'] as String? ?? '',
      courseDisplayName: map['courseDisplayName'] as String? ?? '',
      status: JoinRequestStatus.fromKey(map['status'] as String?),
      createdAt: map['createdAt'] != null
          ? (DateTime.tryParse(map['createdAt'] as String) ?? now)
          : now,
      resolvedAt: map['resolvedAt'] != null
          ? DateTime.tryParse(map['resolvedAt'] as String)
          : null,
      resolvedByUid: map['resolvedByUid'] as String?,
    );
  }
}
