enum ChatCategory {
  all,
  teachers,
  groups,
  announcements;

  static ChatCategory fromString(String? value) {
    switch (value) {
      case 'teachers':
        return ChatCategory.teachers;
      case 'groups':
        return ChatCategory.groups;
      case 'announcements':
        return ChatCategory.announcements;
      case 'all':
      default:
        return ChatCategory.all;
    }
  }
}

class ChatItemModel {
  const ChatItemModel({
    required this.id,
    required this.studentIndex,
    required this.title,
    required this.subtitle,
    required this.lastMessage,
    required this.time,
    required this.category,
    this.unreadCount = 0,
    this.unreadByUser = const {},
    this.isOnline = false,
    this.participantUids = const [],
    this.studentId,
    this.studentName,
    this.className,
    this.teacherUid,
    this.teacherName,
    this.teacherBranch,
    this.parentUid,
    this.parentName,
    this.lastMessageTime,
    this.lastMessageId,
    this.lastSenderUid,
    this.lastSenderName,
  });

  final String id;
  final int studentIndex;
  final String title;
  final String subtitle;
  final String lastMessage;
  final String time;
  final ChatCategory category;
  final int unreadCount;
  final Map<String, int> unreadByUser;
  final bool isOnline;
  final List<String> participantUids;
  final String? studentId;
  final String? studentName;
  final String? className;
  final String? teacherUid;
  final String? teacherName;
  final String? teacherBranch;
  final String? parentUid;
  final String? parentName;
  final DateTime? lastMessageTime;
  final String? lastMessageId;
  final String? lastSenderUid;
  final String? lastSenderName;

  /// Görüntüleyen kullanıcıya özel okunmamış mesaj sayısını döndürür.
  int unreadCountFor(String? viewerUid) {
    if (viewerUid != null && viewerUid.isNotEmpty) {
      if (unreadByUser.containsKey(viewerUid)) {
        return unreadByUser[viewerUid] ?? 0;
      }
      if (lastSenderUid != null && lastSenderUid == viewerUid) {
        return 0;
      }
    }
    return unreadCount;
  }

  /// Görüntüleyen kullanıcıya göre doğru karşı taraf başlığını döndürür.
  String displayTitleFor(String? viewerUid) {
    if (viewerUid != null && viewerUid.isNotEmpty) {
      if (viewerUid == parentUid &&
          teacherName != null &&
          teacherName!.trim().isNotEmpty) {
        return teacherName!.trim();
      }
      if (viewerUid == teacherUid &&
          parentName != null &&
          parentName!.trim().isNotEmpty) {
        if (studentName != null && studentName!.trim().isNotEmpty) {
          return '${parentName!.trim()} (${studentName!.trim()} Velisi)';
        }
        return parentName!.trim();
      }
    }
    return title;
  }

  /// Görüntüleyen kullanıcıya göre doğru karşı taraf alt başlığını döndürür.
  String displaySubtitleFor(String? viewerUid) {
    if (viewerUid != null && viewerUid.isNotEmpty) {
      if (viewerUid == parentUid) {
        final branch = teacherBranch?.trim() ?? '';
        final cls = className?.trim() ?? '';
        if (branch.isNotEmpty && cls.isNotEmpty) {
          return '$branch ($cls)';
        }
        if (branch.isNotEmpty) return branch;
        if (cls.isNotEmpty) return '$cls Öğretmeni';
      }
      if (viewerUid == teacherUid) {
        final cls = className?.trim() ?? '';
        if (cls.isNotEmpty) return '$cls Velisi';
      }
    }
    return subtitle;
  }

  String avatarInitialsFor(String? viewerUid) {
    final resolvedTitle = displayTitleFor(viewerUid).trim();
    if (resolvedTitle.isEmpty) return 'S';
    return resolvedTitle
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase())
        .take(2)
        .join();
  }

  ChatItemModel copyWith({
    String? id,
    int? studentIndex,
    String? title,
    String? subtitle,
    String? lastMessage,
    String? time,
    ChatCategory? category,
    int? unreadCount,
    Map<String, int>? unreadByUser,
    bool? isOnline,
    List<String>? participantUids,
    String? studentId,
    String? studentName,
    String? className,
    String? teacherUid,
    String? teacherName,
    String? teacherBranch,
    String? parentUid,
    String? parentName,
    DateTime? lastMessageTime,
    String? lastMessageId,
    String? lastSenderUid,
    String? lastSenderName,
  }) {
    return ChatItemModel(
      id: id ?? this.id,
      studentIndex: studentIndex ?? this.studentIndex,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      lastMessage: lastMessage ?? this.lastMessage,
      time: time ?? this.time,
      category: category ?? this.category,
      unreadCount: unreadCount ?? this.unreadCount,
      unreadByUser: unreadByUser ?? this.unreadByUser,
      isOnline: isOnline ?? this.isOnline,
      participantUids: participantUids ?? this.participantUids,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      className: className ?? this.className,
      teacherUid: teacherUid ?? this.teacherUid,
      teacherName: teacherName ?? this.teacherName,
      teacherBranch: teacherBranch ?? this.teacherBranch,
      parentUid: parentUid ?? this.parentUid,
      parentName: parentName ?? this.parentName,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastSenderUid: lastSenderUid ?? this.lastSenderUid,
      lastSenderName: lastSenderName ?? this.lastSenderName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentIndex': studentIndex,
      'title': title,
      'subtitle': subtitle,
      'lastMessage': lastMessage,
      'time': time,
      'category': category.name,
      'unreadCount': unreadCount,
      'unreadByUser': unreadByUser,
      'isOnline': isOnline,
      'participantUids': participantUids,
      if (studentId != null) 'studentId': studentId,
      if (studentName != null) 'studentName': studentName,
      if (className != null) 'className': className,
      if (teacherUid != null) 'teacherUid': teacherUid,
      if (teacherName != null) 'teacherName': teacherName,
      if (teacherBranch != null) 'teacherBranch': teacherBranch,
      if (parentUid != null) 'parentUid': parentUid,
      if (parentName != null) 'parentName': parentName,
      if (lastMessageTime != null)
        'lastMessageTime': lastMessageTime!.toIso8601String(),
      if (lastMessageId != null) 'lastMessageId': lastMessageId,
      if (lastSenderUid != null) 'lastSenderUid': lastSenderUid,
      if (lastSenderName != null) 'lastSenderName': lastSenderName,
    };
  }

  factory ChatItemModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    final rawUnreadMap = map['unreadByUser'];
    final parsedUnreadByUser = <String, int>{};
    if (rawUnreadMap is Map) {
      rawUnreadMap.forEach((key, value) {
        if (key != null && value is num) {
          parsedUnreadByUser[key.toString()] = value.toInt();
        }
      });
    }

    return ChatItemModel(
      id: docId ?? (map['id'] as String? ?? ''),
      studentIndex: (map['studentIndex'] as num?)?.toInt() ?? 0,
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      lastMessage: map['lastMessage'] as String? ?? '',
      time: map['time'] as String? ?? '',
      category: ChatCategory.fromString(map['category'] as String?),
      unreadCount: (map['unreadCount'] as num?)?.toInt() ?? 0,
      unreadByUser: parsedUnreadByUser,
      isOnline: map['isOnline'] as bool? ?? false,
      participantUids:
          List<String>.from(map['participantUids'] as List? ?? const []),
      studentId: map['studentId'] as String?,
      studentName: map['studentName'] as String?,
      className: map['className'] as String?,
      teacherUid: map['teacherUid'] as String?,
      teacherName: map['teacherName'] as String?,
      teacherBranch: map['teacherBranch'] as String?,
      parentUid: map['parentUid'] as String?,
      parentName: map['parentName'] as String?,
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.tryParse(map['lastMessageTime'] as String)
          : null,
      lastMessageId: map['lastMessageId'] as String?,
      lastSenderUid: map['lastSenderUid'] as String?,
      lastSenderName: map['lastSenderName'] as String?,
    );
  }
}
