import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/data/repositories/chat_repository.dart';

class ChatService {
  const ChatService(this._repository);

  final ChatRepository _repository;

  Stream<List<ChatItemModel>> streamUserChats(String userUid) {
    return _repository.streamUserChats(userUid);
  }

  Stream<List<ChatMessageModel>> streamChatMessages({
    required String chatId,
    String? currentUserId,
  }) {
    return _repository.streamChatMessages(
      chatId: chatId,
      currentUserId: currentUserId,
    );
  }

  Future<void> sendMessage({
    required String chatId,
    required ChatMessageModel message,
  }) {
    return _repository.sendMessage(chatId: chatId, message: message);
  }

  Future<ChatItemModel> createOrGetIndividualChat({
    required String teacherUid,
    required String teacherName,
    required String parentUid,
    required String parentName,
    required String studentName,
    required String className,
  }) {
    return _repository.createOrGetIndividualChat(
      teacherUid: teacherUid,
      teacherName: teacherName,
      parentUid: parentUid,
      parentName: parentName,
      studentName: studentName,
      className: className,
    );
  }

  Future<void> markChatAsRead({
    required String chatId,
    required String userUid,
  }) {
    return _repository.markChatAsRead(chatId: chatId, userUid: userUid);
  }
}
