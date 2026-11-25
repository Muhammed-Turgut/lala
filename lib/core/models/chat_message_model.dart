class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.chatId,
    required this.senderName,
    required this.text,
    required this.time,
    required this.isMe,
    this.senderUid,
    this.createdAt,
  });

  final String id;
  final String chatId;
  final String senderName;
  final String text;
  final String time;
  final bool isMe;
  final String? senderUid;
  final DateTime? createdAt;

  ChatMessageModel copyWith({
    String? id,
    String? chatId,
    String? senderName,
    String? text,
    String? time,
    bool? isMe,
    String? senderUid,
    DateTime? createdAt,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderName: senderName ?? this.senderName,
      text: text ?? this.text,
      time: time ?? this.time,
      isMe: isMe ?? this.isMe,
      senderUid: senderUid ?? this.senderUid,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderName': senderName,
      'text': text,
      'time': time,
      'isMe': isMe,
      if (senderUid != null) 'senderUid': senderUid,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory ChatMessageModel.fromMap(
    Map<String, dynamic> map, {
    String? docId,
    String? currentUserId,
  }) {
    final senderUid = map['senderUid'] as String?;
    final isMeVal = (currentUserId != null && senderUid != null)
        ? (senderUid == currentUserId)
        : (map['isMe'] as bool? ?? false);

    return ChatMessageModel(
      id: docId ?? (map['id'] as String? ?? ''),
      chatId: map['chatId'] as String? ?? '',
      senderName: map['senderName'] as String? ?? '',
      text: map['text'] as String? ?? '',
      time: map['time'] as String? ?? '',
      isMe: isMeVal,
      senderUid: senderUid,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }
}
