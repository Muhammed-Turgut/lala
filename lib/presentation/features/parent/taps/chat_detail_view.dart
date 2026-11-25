import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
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

  static const List<ChatMessageModel> _defaultMessages = [
    ChatMessageModel(
      id: 'm1',
      chatId: 'default',
      senderName: 'Veli',
      text: 'İyi günler hocam. Yarınki etkinlik saat kaçtaydı acaba?',
      time: '14:30',
      isMe: false,
    ),
    ChatMessageModel(
      id: 'm2',
      chatId: 'default',
      senderName: 'Canan Öğretmen',
      text: 'Merhaba velimiz. Etkinliğimiz sabah 10:00da başlayacaktır.',
      time: '14:32',
      isMe: true,
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final teacherVm = context.read<TeacherProfileViewModel>();
    final senderName = teacherVm.state.displayName.isNotEmpty
        ? teacherVm.state.displayName
        : (user.displayName ?? 'Öğretmen');

    setState(() => _isSending = true);

    _messageController.clear();

    await context.read<ChatViewModel>().sendMessage(
          chatId: widget.chatItem.id,
          senderId: user.uid,
          senderName: senderName,
          text: text,
          isTeacher: true,
        );

    if (!mounted) return;
    setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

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
                widget.chatItem.title.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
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
                    widget.chatItem.title,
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
                    widget.chatItem.subtitle,
                    style: const TextStyle(
                      fontSize: 11,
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
          // Canlı Firestore Mesaj Akışı Listesi
          Expanded(
            child: StreamBuilder<List<ChatMessageModel>>(
              stream: context.read<ChatViewModel>().streamChatMessages(
                    chatId: widget.chatItem.id,
                    currentUserId: user?.uid,
                  ),
              builder: (context, snapshot) {
                final liveMessages = snapshot.data ?? const [];
                final messages =
                    liveMessages.isNotEmpty ? liveMessages : _defaultMessages;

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

          // Alt Mesaj Yazma Alanı (CustomTextField + CustomButton)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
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
              color: isMe ? AppColors.activeBorderColor : AppColors.borderColor,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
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
                color: isMe ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
