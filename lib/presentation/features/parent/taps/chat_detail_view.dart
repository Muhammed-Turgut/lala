import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/error_handler.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class ChatDetailView extends StatefulWidget {
  const ChatDetailView({
    super.key,
    required this.chatItem,
  });

  final ChatItemModel chatItem;

  @override
  State<ChatDetailView> createState() => _ChatDetailViewState();
}

class _ChatDetailViewState extends State<ChatDetailView> {
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;
  String? _lastAutoReadMessageId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<ChatViewModel>().markChatAsRead(
              chatId: widget.chatItem.id,
              userUid: user.uid,
            );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  ({String senderName, bool isTeacher}) _resolveSenderIdentity(User user) {
    final parentState = context.read<ParentProfileViewModel>().state;
    final teacherState = context.read<TeacherProfileViewModel>().state;

    if (parentState.parent != null && parentState.parent!.uid == user.uid) {
      return (senderName: parentState.displayName, isTeacher: false);
    }

    if (teacherState.teacher != null && teacherState.teacher!.uid == user.uid) {
      return (
        senderName: teacherState.displayName.isNotEmpty
            ? teacherState.displayName
            : 'Öğretmen',
        isTeacher: true,
      );
    }

    if (widget.chatItem.parentUid == user.uid) {
      return (
        senderName: widget.chatItem.parentName ?? user.displayName ?? 'Veli',
        isTeacher: false,
      );
    }

    if (widget.chatItem.teacherUid == user.uid) {
      return (
        senderName:
            widget.chatItem.teacherName ?? user.displayName ?? 'Öğretmen',
        isTeacher: true,
      );
    }

    return (
      senderName: user.displayName ?? 'Kullanıcı',
      isTeacher: false,
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final sender = _resolveSenderIdentity(user);

    setState(() => _isSending = true);
    _messageController.clear();

    final ok = await context.read<ChatViewModel>().sendMessage(
          chatId: widget.chatItem.id,
          senderId: user.uid,
          senderName: sender.senderName,
          text: text,
          isTeacher: sender.isTeacher,
          chatItem: widget.chatItem,
        );

    if (!mounted) return;
    setState(() => _isSending = false);

    if (!ok) {
      if (_messageController.text.isEmpty) {
        _messageController.text = text;
      }
      final errorMsg =
          context.read<ChatViewModel>().state.localizedErrorMessage;
      CommonMessageBar.showError(
        context,
        errorMsg ?? 'Mesaj gönderilirken bir sorun oluştu.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final currentUid = user?.uid;
    final displayTitle = widget.chatItem.displayTitleFor(currentUid);
    final displaySubtitle = widget.chatItem.displaySubtitleFor(currentUid);
    final avatarInitials = widget.chatItem.avatarInitialsFor(currentUid);

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        leadingWidth: 54,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0, top: 8.0, bottom: 8.0),
          child: CustomBackButton(
            onTap: () {
              Navigator.pop(context);
            },
          ),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              child: Text(
                avatarInitials,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Sora',
                  color: AppColors.secondaryColor,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    displaySubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'Sora',
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessageModel>>(
              stream: context.read<ChatViewModel>().streamChatMessages(
                    chatId: widget.chatItem.id,
                    currentUserId: currentUid,
                  ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.secondaryColor,
                    ),
                  );
                }

                if (snapshot.hasError && !snapshot.hasData) {
                  final appError = ErrorHandler.handle(snapshot.error);
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        appError.localizedMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: Colors.black54,
                          height: 1.4,
                        ),
                      ),
                    ),
                  );
                }

                final messages = snapshot.data ?? const [];
                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        '$displayTitle ile sohbet başlatıldı.\nİlk mesajınızı aşağıdan gönderebilirsiniz.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: Colors.black54,
                          height: 1.4,
                        ),
                      ),
                    ),
                  );
                }

                final lastMsg = messages.last;
                if (currentUid != null &&
                    currentUid.isNotEmpty &&
                    lastMsg.senderUid != null &&
                    lastMsg.senderUid != currentUid &&
                    _lastAutoReadMessageId != lastMsg.id) {
                  _lastAutoReadMessageId = lastMsg.id;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    context.read<ChatViewModel>().markChatAsRead(
                          chatId: widget.chatItem.id,
                          userUid: currentUid,
                        );
                  });
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return _buildMessageBubble(message);
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppColors.borderColor, width: 2),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _messageController,
                      hintText: 'Mesajınızı yazın...',
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CustomButton(
                    minimumSize: const Size(44, 44),
                    borderRadius: 14,
                    borderColor: AppColors.activeBorderColor,
                    borderWidth: 2,
                    backgroundColor: AppColors.secondaryColor,
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.activeBorderColor,
                        offset: Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                    isLoading: _isSending,
                    vertical: 8,
                    horizontal: 12,
                    onPressButton: _sendMessage,
                    child: const Text(
                      'Gönder',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel message) {
    final isMe = message.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? AppColors.secondaryColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          border: Border.all(
            color: isMe ? AppColors.activeBorderColor : AppColors.borderColor,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  isMe ? AppColors.activeBorderColor : AppColors.borderColor,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe && message.senderName.trim().isNotEmpty) ...[
              Text(
                message.senderName,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: AppColors.secondaryColor,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(
              message.text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                fontFamily: 'Sora',
                color: isMe ? Colors.white : Colors.black87,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message.time,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                fontFamily: 'Sora',
                color: isMe ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
