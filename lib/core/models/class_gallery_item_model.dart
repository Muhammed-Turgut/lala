class ClassGalleryItemModel {
  const ClassGalleryItemModel({
    required this.id,
    required this.classId,
    required this.imageUrl,
    required this.teacherUid,
    required this.teacherName,
    this.teacherBranch,
    this.caption,
    this.createdAt,
    this.likeUids = const [],
    this.commentCount = 0,
  });

  final String id;
  final String classId;
  final String imageUrl;
  final String teacherUid;
  final String teacherName;
  final String? teacherBranch;
  final String? caption;
  final DateTime? createdAt;
  final List<String> likeUids;
  final int commentCount;

  int get likeCount => likeUids.length;

  bool isLikedBy(String userUid) => likeUids.contains(userUid);

  ClassGalleryItemModel copyWith({
    String? id,
    String? classId,
    String? imageUrl,
    String? teacherUid,
    String? teacherName,
    String? teacherBranch,
    String? caption,
    DateTime? createdAt,
    List<String>? likeUids,
    int? commentCount,
  }) {
    return ClassGalleryItemModel(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      imageUrl: imageUrl ?? this.imageUrl,
      teacherUid: teacherUid ?? this.teacherUid,
      teacherName: teacherName ?? this.teacherName,
      teacherBranch: teacherBranch ?? this.teacherBranch,
      caption: caption ?? this.caption,
      createdAt: createdAt ?? this.createdAt,
      likeUids: likeUids ?? this.likeUids,
      commentCount: commentCount ?? this.commentCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'classId': classId,
      'imageUrl': imageUrl,
      'teacherUid': teacherUid,
      'teacherName': teacherName,
      if (teacherBranch != null) 'teacherBranch': teacherBranch,
      if (caption != null) 'caption': caption,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
      'likeUids': likeUids,
      'commentCount': commentCount,
    };
  }

  factory ClassGalleryItemModel.fromMap(
    Map<String, dynamic> map, [
    String? docId,
  ]) {
    return ClassGalleryItemModel(
      id: docId ?? (map['id'] as String? ?? ''),
      classId: map['classId'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      teacherUid: map['teacherUid'] as String? ?? '',
      teacherName: map['teacherName'] as String? ?? '',
      teacherBranch: map['teacherBranch'] as String?,
      caption: map['caption'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
      likeUids: List<String>.from(map['likeUids'] as List? ?? const []),
      commentCount: (map['commentCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class GalleryCommentModel {
  const GalleryCommentModel({
    required this.id,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String authorName;
  final String content;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorName': authorName,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory GalleryCommentModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return GalleryCommentModel(
      id: docId ?? (map['id'] as String? ?? ''),
      authorName: map['authorName'] as String? ?? '',
      content: map['content'] as String? ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
