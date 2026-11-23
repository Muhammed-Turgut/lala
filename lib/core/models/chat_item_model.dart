enum ChatCategory {
  all,
  teachers,
  groups,
  announcements,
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
}
