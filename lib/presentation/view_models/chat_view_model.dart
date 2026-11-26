import 'dart:async';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/data/services/chat_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class ChatState extends BaseState {
  const ChatState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.chats = const [],
    this.activeMessages = const [],
  });

  final List<ChatItemModel> chats;
  final List<ChatMessageModel> activeMessages;

  @override
  ChatState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    List<ChatItemModel>? chats,
    List<ChatMessageModel>? activeMessages,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage:
          clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      chats: chats ?? this.chats,
      activeMessages: activeMessages ?? this.activeMessages,
    );
  }
}

class ChatViewModel extends BaseViewModel<ChatState> {
  ChatViewModel(this._service) : super(const ChatState());

  final ChatService _service;
  StreamSubscription<List<ChatItemModel>>? _chatsSub;
  String? _activeUserUid;

  void listenToUserChats(String userUid) {
    if (userUid.isEmpty) return;
    if (_activeUserUid == userUid && _chatsSub != null) return;

    _activeUserUid = userUid;
    _chatsSub?.cancel();
    setLoading(true);

    _chatsSub = _service.streamUserChats(userUid).listen(
      (chats) {
        state = state.copyWith(chats: chats, isLoading: false);
      },
      onError: (e) {
        handleError(e);
      },
    );
  }

  Stream<List<ChatMessageModel>> streamChatMessages({
    required String chatId,
    String? currentUserId,
  }) {
    return _service.streamChatMessages(
      chatId: chatId,
      currentUserId: currentUserId,
    );
  }

  Future<bool> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String text,
    required bool isTeacher,
  }) async {
    final now = DateTime.now();
    final hourStr = now.hour.toString().padLeft(2, '0');
    final minStr = now.minute.toString().padLeft(2, '0');
    final timeStr = '$hourStr:$minStr';

    final message = ChatMessageModel(
      id: '',
      chatId: chatId,
      senderName: senderName,
      text: text.trim(),
      time: timeStr,
      isMe: true,
      senderUid: senderId,
      createdAt: now,
    );

    final result = await executeWithErrorHandling<bool>(() async {
      await _service.sendMessage(chatId: chatId, message: message);
      return true;
    });
    return result ?? false;
  }

  Future<ChatItemModel?> createOrGetIndividualChat({
    required String teacherUid,
    required String teacherName,
    String? teacherBranch,
    required String parentUid,
    required String parentName,
    String? studentId,
    required String studentName,
    required String className,
  }) async {
    return executeWithErrorHandling<ChatItemModel?>(
      () => _service.createOrGetIndividualChat(
        teacherUid: teacherUid,
        teacherName: teacherName,
        teacherBranch: teacherBranch,
        parentUid: parentUid,
        parentName: parentName,
        studentId: studentId,
        studentName: studentName,
        className: className,
      ),
    );
  }

  Future<void> markChatAsRead({
    required String chatId,
    required String userUid,
  }) async {
    await _service.markChatAsRead(chatId: chatId, userUid: userUid);
  }

  @override
  void dispose() {
    _chatsSub?.cancel();
    super.dispose();
  }
}
