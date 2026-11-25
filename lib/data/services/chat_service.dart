import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/data/repositories/chat_repository.dart';

class ChatService {
  const ChatService(this._repository);

  final ChatRepository _repository;

  Stream<List<ChatItemModel>> streamChats(String userUid) {
    return _repository.streamChats(userUid: userUid);
  }

  Stream<List<ChatMessageModel>> streamMessages({
    required String chatId,
    required String currentUserId,
  }) {
    return _repository.streamMessages(
      chatId: chatId,
      currentUserId: currentUserId,
    );
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderUid,
    required String senderName,
    required String text,
    required String time,
  }) {
    final message = ChatMessageModel(
      id: '',
      chatId: chatId,
      senderUid: senderUid,
      senderName: senderName.trim(),
      text: text.trim(),
      time: time,
      isMe: true,
      createdAt: DateTime.now(),
    );
    return _repository.sendMessage(chatId: chatId, message: message);
  }

  Future<String> startOrGetDirectChat({
    required String teacherUid,
    required String parentUid,
    required String title,
    required String subtitle,
    String? studentId,
  }) {
    return _repository.createOrGetDirectChat(
      teacherUid: teacherUid,
      parentUid: parentUid,
      title: title.trim(),
      subtitle: subtitle.trim(),
      studentId: studentId,
    );
  }

  Future<void> markAsRead({
    required String chatId,
    required String userUid,
  }) {
    return _repository.markAsRead(chatId: chatId, userUid: userUid);
  }
}
