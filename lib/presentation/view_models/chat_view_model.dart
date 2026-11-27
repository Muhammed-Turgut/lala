import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/data/services/chat_service.dart';
import 'package:lala/data/services/notification_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

typedef IncomingChatActivityCallback = void Function(
  ChatItemModel chat,
  String recipientUid,
);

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
  ChatViewModel(
    this._service, {
    this._notificationService,
    this._onIncomingChatActivity,
  }) : super(const ChatState());

  final ChatService _service;
  final NotificationService? _notificationService;
  final IncomingChatActivityCallback? _onIncomingChatActivity;

  StreamSubscription<List<ChatItemModel>>? _chatsSub;
  String? _activeUserUid;
  bool _initialChatsSnapshotHandled = false;
  final Map<String, String> _chatMessageSignatures = <String, String>{};

  String _signatureForChat(ChatItemModel chat) {
    return '${chat.lastMessageId ?? ''}|'
        '${chat.lastMessageTime?.toIso8601String() ?? ''}|'
        '${chat.lastMessage}';
  }

  void listenToUserChats(String userUid) {
    if (userUid.isEmpty) return;
    if (_activeUserUid == userUid && _chatsSub != null) return;

    _activeUserUid = userUid;
    _initialChatsSnapshotHandled = false;
    _chatMessageSignatures.clear();
    _chatsSub?.cancel();
    setLoading(true);

    _chatsSub = _service.streamUserChats(userUid).listen(
      (chats) {
        if (!_initialChatsSnapshotHandled) {
          _initialChatsSnapshotHandled = true;
          for (final c in chats) {
            _chatMessageSignatures[c.id] = _signatureForChat(c);
          }
        } else {
          for (final c in chats) {
            final nextSig = _signatureForChat(c);
            final prevSig = _chatMessageSignatures[c.id];
            _chatMessageSignatures[c.id] = nextSig;

            final hasNewMessage = prevSig != nextSig &&
                c.lastMessage.trim().isNotEmpty &&
                c.lastMessage != 'Sohbet başlatıldı.';
            final fromOtherUser = c.lastSenderUid != null &&
                c.lastSenderUid!.isNotEmpty &&
                c.lastSenderUid != userUid;

            if (hasNewMessage && fromOtherUser) {
              _onIncomingChatActivity?.call(c, userUid);
            }
          }
        }

        state = state.copyWith(
          chats: chats,
          isLoading: false,
          clearError: true,
          clearErrorMessage: true,
        );
      },
      onError: (e) {
        debugPrint('ChatViewModel.listenToUserChats error: $e');
        _chatsSub = null;
        _activeUserUid = null;
        state = state.copyWith(isLoading: false);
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

  List<String> _resolveRecipientUids({
    required String chatId,
    required String senderId,
    required ChatItemModel? resolvedChat,
  }) {
    final candidates = <String>{
      ...(resolvedChat?.participantUids ?? const <String>[]),
      if (resolvedChat?.teacherUid != null) resolvedChat!.teacherUid!,
      if (resolvedChat?.parentUid != null) resolvedChat!.parentUid!,
    };

    if (candidates.where((u) => u.trim().isNotEmpty && u != senderId).isEmpty &&
        chatId.startsWith('chat_')) {
      final parts = chatId.substring(5).split('_');
      if (parts.length == 2) {
        candidates.addAll(parts);
      }
    }

    return candidates
        .map((u) => u.trim())
        .where((u) => u.isNotEmpty && u != senderId)
        .toList();
  }

  NotificationRecipientRole _resolveRecipientRole({
    required String recipientUid,
    required bool senderIsTeacher,
    required ChatItemModel? resolvedChat,
  }) {
    if (resolvedChat?.parentUid != null &&
        resolvedChat!.parentUid == recipientUid) {
      return NotificationRecipientRole.parent;
    }
    if (resolvedChat?.teacherUid != null &&
        resolvedChat!.teacherUid == recipientUid) {
      return NotificationRecipientRole.teacher;
    }
    return senderIsTeacher
        ? NotificationRecipientRole.parent
        : NotificationRecipientRole.teacher;
  }

  Future<bool> sendMessage({
    required String chatId,
    required String senderId,
    required String senderName,
    required String text,
    required bool isTeacher,
    ChatItemModel? chatItem,
  }) async {
    final now = DateTime.now();
    final hourStr = now.hour.toString().padLeft(2, '0');
    final minStr = now.minute.toString().padLeft(2, '0');
    final timeStr = '$hourStr:$minStr';
    final trimmedText = text.trim();

    ChatItemModel? resolvedChat = chatItem;
    if (resolvedChat == null) {
      for (final c in state.chats) {
        if (c.id == chatId) {
          resolvedChat = c;
          break;
        }
      }
    }

    final recipientUids = _resolveRecipientUids(
      chatId: chatId,
      senderId: senderId,
      resolvedChat: resolvedChat,
    );

    final message = ChatMessageModel(
      id: '',
      chatId: chatId,
      senderName: senderName,
      text: trimmedText,
      time: timeStr,
      isMe: true,
      senderUid: senderId,
      createdAt: now,
    );

    final result = await executeWithErrorHandling<bool>(() async {
      final savedMsg = await _service.sendMessage(
        chatId: chatId,
        message: message,
        recipientUids: recipientUids,
      );

      if (_notificationService != null && recipientUids.isNotEmpty) {
        try {
          final title = isTeacher
              ? '$senderName (Öğretmen Mesajı)'
              : '$senderName (Veli Mesajı)';
          final notifId = 'chat_msg_${savedMsg.id}';

          final outgoing = recipientUids
              .map(
                (recipientUid) => AppNotificationModel(
                  id: notifId,
                  recipientUid: recipientUid,
                  recipientRole: _resolveRecipientRole(
                    recipientUid: recipientUid,
                    senderIsTeacher: isTeacher,
                    resolvedChat: resolvedChat,
                  ),
                  type: AppNotificationType.chatMessage,
                  title: title,
                  body: trimmedText,
                  className: resolvedChat?.className,
                  studentId: resolvedChat?.studentId,
                  studentName: resolvedChat?.studentName,
                  targetEntityId: chatId,
                  senderUid: senderId,
                  senderName: senderName,
                  createdAt: now,
                ),
              )
              .toList();

          await _notificationService.sendNotificationsBatch(outgoing);
        } catch (e) {
          debugPrint('ChatViewModel notification dispatch error: $e');
        }
      }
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

  void reset() {
    _chatsSub?.cancel();
    _chatsSub = null;
    _activeUserUid = null;
    _initialChatsSnapshotHandled = false;
    _chatMessageSignatures.clear();
    state = const ChatState();
  }

  @override
  void dispose() {
    _chatsSub?.cancel();
    super.dispose();
  }
}
