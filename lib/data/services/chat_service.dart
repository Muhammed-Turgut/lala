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

  Future<ChatMessageModel> sendMessage({
    required String chatId,
    required ChatMessageModel message,
    List<String> recipientUids = const [],
  }) {
    return _repository.sendMessage(
      chatId: chatId,
      message: message,
      recipientUids: recipientUids,
    );
  }

  Future<ChatItemModel> createOrGetIndividualChat({
    required String teacherUid,
    required String teacherName,
    String? teacherBranch,
    required String parentUid,
    required String parentName,
    String? studentId,
    required String studentName,
    required String className,
  }) {
    return _repository.createOrGetIndividualChat(
      teacherUid: teacherUid,
      teacherName: teacherName,
      teacherBranch: teacherBranch,
      parentUid: parentUid,
      parentName: parentName,
      studentId: studentId,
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
