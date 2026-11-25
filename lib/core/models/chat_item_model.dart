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
    this.isOnline = false,
    this.participantUids = const [],
    this.studentId,
    this.lastMessageTime,
  });

  final String id;
  final int studentIndex;
  final String title;
  final String subtitle;
  final String lastMessage;
  final String time;
  final ChatCategory category;
  final int unreadCount;
  final bool isOnline;
  final List<String> participantUids;
  final String? studentId;
  final DateTime? lastMessageTime;

  ChatItemModel copyWith({
    String? id,
    int? studentIndex,
    String? title,
    String? subtitle,
    String? lastMessage,
    String? time,
    ChatCategory? category,
    int? unreadCount,
    bool? isOnline,
    List<String>? participantUids,
    String? studentId,
    DateTime? lastMessageTime,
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
      isOnline: isOnline ?? this.isOnline,
      participantUids: participantUids ?? this.participantUids,
      studentId: studentId ?? this.studentId,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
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
      'isOnline': isOnline,
      'participantUids': participantUids,
      if (studentId != null) 'studentId': studentId,
      if (lastMessageTime != null)
        'lastMessageTime': lastMessageTime!.toIso8601String(),
    };
  }

  factory ChatItemModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ChatItemModel(
      id: docId ?? (map['id'] as String? ?? ''),
      studentIndex: (map['studentIndex'] as num?)?.toInt() ?? 0,
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      lastMessage: map['lastMessage'] as String? ?? '',
      time: map['time'] as String? ?? '',
      category: ChatCategory.fromString(map['category'] as String?),
      unreadCount: (map['unreadCount'] as num?)?.toInt() ?? 0,
      isOnline: map['isOnline'] as bool? ?? false,
      participantUids:
          List<String>.from(map['participantUids'] as List? ?? const []),
      studentId: map['studentId'] as String?,
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.tryParse(map['lastMessageTime'] as String)
          : null,
    );
  }
}
