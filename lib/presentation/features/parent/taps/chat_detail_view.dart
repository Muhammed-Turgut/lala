import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/error_handler.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/data/services/profile_service.dart';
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
    this.onBack,
  });

  final ChatItemModel chatItem;
  final VoidCallback? onBack;

  @override
  State<ChatDetailView> createState() => _ChatDetailViewState();
}

class _ChatDetailViewState extends State<ChatDetailView> {
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;
  String? _lastAutoReadMessageId;
  String? _counterpartyPhotoUrl;
  StreamSubscription? _photoSub;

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
        _loadCounterpartyPhoto(user.uid);
      }
    });
  }

  @override
  void didUpdateWidget(covariant ChatDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chatItem.id != widget.chatItem.id) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _loadCounterpartyPhoto(user.uid);
      }
    }
  }

  void _loadCounterpartyPhoto(String currentUid) {
    _photoSub?.cancel();
    _photoSub = null;

    try {
      final profileService = context.read<ProfileService>();
      final teacherUid = widget.chatItem.teacherUid;
      final parentUid = widget.chatItem.parentUid;

      String? otherUid;
      bool isTeacherHint = false;

      if (teacherUid != null && teacherUid.isNotEmpty && teacherUid != currentUid) {
        otherUid = teacherUid;
        isTeacherHint = true;
      } else if (parentUid != null && parentUid.isNotEmpty && parentUid != currentUid) {
        otherUid = parentUid;
        isTeacherHint = false;
      } else {
        otherUid = widget.chatItem.participantUids.firstWhere(
          (uid) => uid != currentUid,
          orElse: () => '',
        );
      }

      if (otherUid == null || otherUid.isEmpty) return;

      if (isTeacherHint) {
        _photoSub = profileService.streamTeacherProfile(otherUid).listen((teacher) {
          if (!mounted) return;
          if (teacher?.photoUrl != null && teacher!.photoUrl!.trim().isNotEmpty) {
            setState(() {
              _counterpartyPhotoUrl = teacher.photoUrl!.trim();
            });
          }
        });
      } else {
        _photoSub = profileService.streamParentProfile(otherUid).listen((parent) {
          if (!mounted) return;
          if (parent?.photoUrl != null && parent!.photoUrl!.trim().isNotEmpty) {
            setState(() {
              _counterpartyPhotoUrl = parent.photoUrl!.trim();
            });
          } else {
            profileService.getTeacherProfile(otherUid!).then((teacher) {
              if (mounted && teacher?.photoUrl != null && teacher!.photoUrl!.trim().isNotEmpty) {
                setState(() {
                  _counterpartyPhotoUrl = teacher.photoUrl!.trim();
                });
              }
            });
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _photoSub?.cancel();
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

    final hasPhoto = _counterpartyPhotoUrl != null &&
        _counterpartyPhotoUrl!.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Row(
                children: [
                  CustomBackButton(
                    width: 32,
                    height: 32,
                    onTap: () {
                      if (widget.onBack != null) {
                        widget.onBack!();
                      } else if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.inactiveBorder,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderColor, width: 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: hasPhoto
                          ? Image.network(
                              _counterpartyPhotoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: SvgPicture.asset(
                                  AppAssets.defaultUserIcon,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: SvgPicture.asset(
                                AppAssets.defaultUserIcon,
                                fit: BoxFit.contain,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          displaySubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Sora',
                            color: AppColors.secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 85),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final currentDateLabel = _formatDateDivider(message.createdAt);
                    final bool showDivider;
                    if (index == 0) {
                      showDivider = true;
                    } else {
                      final prevDateLabel =
                          _formatDateDivider(messages[index - 1].createdAt);
                      showDivider = currentDateLabel != prevDateLabel;
                    }

                    if (showDivider) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildDateDivider(currentDateLabel),
                          _buildMessageBubble(message),
                        ],
                      );
                    }

                    return _buildMessageBubble(message);
                  },
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _messageController,
                        hintText: 'Mesajınızı yazın...',
                        borderColor: AppColors.purpleBorderColor,
                        activeBorderColor: AppColors.purpleBorderColor,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CustomButton(
                      minimumSize: const Size(48, 48),
                      width: 48,
                      height: 48,
                      borderRadius: 14,
                      borderColor: AppColors.purpleBorderColor,
                      borderWidth: 2,
                      backgroundColor: AppColors.purpleColor,
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.purpleBorderColor,
                          offset: Offset(2, 2),
                          blurRadius: 0,
                        ),
                      ],
                      isLoading: _isSending,
                      vertical: 0,
                      horizontal: 0,
                      onPressButton: _sendMessage,
                      child: SvgPicture.asset(
                        AppAssets.sendIcon,
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel message) {
    final isMe = message.isMe;
    final isGroupChat = widget.chatItem.category == ChatCategory.groups;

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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe && isGroupChat && message.senderName.trim().isNotEmpty) ...[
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

  String _formatDateDivider(DateTime? dt) {
    if (dt == null) return 'Bugün';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final msgDate = DateTime(dt.year, dt.month, dt.day);

    if (msgDate == today) {
      return 'Bugün';
    } else if (msgDate == yesterday) {
      return 'Dün';
    }

    const months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık'
    ];

    final dayStr = dt.day.toString();
    final monthStr = months[dt.month - 1];

    if (dt.year == now.year) {
      return '$dayStr $monthStr';
    } else {
      return '$dayStr $monthStr ${dt.year}';
    }
  }

  Widget _buildDateDivider(String dateText) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.inactiveBorder,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor, width: 1.5),
        ),
        child: Text(
          dateText,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
