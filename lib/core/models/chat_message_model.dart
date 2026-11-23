class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.chatId,
    required this.senderName,
    required this.text,
    required this.time,
    required this.isMe,
  });

  final String id;
  final String chatId;
  final String senderName;
  final String text;
  final String time;
  final bool isMe;
}
