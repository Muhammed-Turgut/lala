import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/ai_chat_message_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/presentation/view_models/teacher_ai_chat_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

export 'package:lala/core/models/ai_chat_message_model.dart';

class TeacherAiChatView extends StatefulWidget {
  const TeacherAiChatView({super.key});

  @override
  State<TeacherAiChatView> createState() => _TeacherAiChatViewState();
}

class _TeacherAiChatViewState extends State<TeacherAiChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;
  bool _didInitialScroll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final teacher = _resolveTeacher();
      context.read<TeacherAiChatViewModel>().initialize(teacher);
    });
  }

  TeacherModel _resolveTeacher() {
    final user = FirebaseAuth.instance.currentUser;
    final profileState = context.read<TeacherProfileViewModel>().state;
    final teacher = profileState.teacher;

    final userUid = user?.uid.trim() ?? '';
    final teacherUid = teacher?.uid.trim() ?? '';
    final effectiveUid = userUid.isNotEmpty
        ? userUid
        : (teacherUid.isNotEmpty ? teacherUid : 'guest_teacher');

    final firstName = (teacher?.firstName.trim().isNotEmpty == true)
        ? teacher!.firstName.trim()
        : (user?.displayName?.split(' ').first ?? 'Değerli');
    final lastName = (teacher?.lastName.trim().isNotEmpty == true)
        ? teacher!.lastName.trim()
        : (user?.displayName?.split(' ').skip(1).join(' ') ?? 'Öğretmen');

    return TeacherModel(
      uid: effectiveUid,
      firstName: firstName,
      lastName: lastName,
      email: user?.email ?? teacher?.email ?? 'ogretmen@okul.k12.tr',
      createdAt: teacher?.createdAt ?? DateTime.now(),
      title: teacher?.subject ?? teacher?.title ?? 'Sınıf Öğretmeni',
      schoolName: teacher?.schoolName,
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final maxExtent = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(maxExtent);
      } else {
        _scrollController.animateTo(
          maxExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage([String? customText]) {
    final text = (customText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    final teacher = _resolveTeacher();
    if (customText == null) {
      _messageController.clear();
    }

    context.read<TeacherAiChatViewModel>().sendMessage(
          teacher: teacher,
          userText: text,
        );

    _scrollToBottom();
  }

  String _formatDateDivider(DateTime dt) {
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
      'Aralık',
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

  @override
  Widget build(BuildContext context) {
    final aiState = context.watch<TeacherAiChatViewModel>().state;
    final messages = aiState.messages;
    final isTyping = aiState.isTyping;

    if (messages.isNotEmpty) {
      if (!_didInitialScroll) {
        _didInitialScroll = true;
        _lastMessageCount = messages.length;
        _scrollToBottom(jump: true);
      } else if (messages.length != _lastMessageCount) {
        _lastMessageCount = messages.length;
        _scrollToBottom();
      }
    }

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
                    width: 34,
                    height: 34,
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/teacher_home');
                      }
                    },
                  ),
                  const SizedBox(width: 10),
                  Image.asset(
                    AppAssets.appLogo,
                    width: 42,
                    height: 42,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lala AI Asistanı',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 1),
                        Text(
                          'DeepSeek · Öğretmen Hafıza Sistemi',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Sora',
                            color: AppColors.purpleColor,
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
            child: aiState.isLoading && messages.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.purpleColor,
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 85),
                    itemCount: messages.length + (isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == messages.length) {
                        return _buildTypingIndicator();
                      }

                      final message = messages[index];
                      final currentDateLabel =
                          _formatDateDivider(message.timestamp);
                      final bool showDivider;
                      if (index == 0) {
                        showDivider = true;
                      } else {
                        final prevDateLabel = _formatDateDivider(
                          messages[index - 1].timestamp,
                        );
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
                  ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildInputArea(),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(AiChatMessage message) {
    final isUser = message.isUser;
    final timeStr =
        '${message.timestamp.hour.toString().padLeft(2, '0')}:${message.timestamp.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser ? AppColors.purpleColor : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: isUser
                    ? Border.all(
                        color: AppColors.purpleBorderColor,
                        width: 2,
                      )
                    : null,
                boxShadow: isUser
                    ? const [
                        BoxShadow(
                          color: AppColors.purpleBorderColor,
                          offset: Offset(2, 2),
                          blurRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Sora',
                      height: 1.35,
                      color: isUser ? Colors.white : Colors.black87,
                      fontWeight:
                          isUser ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        timeStr,
                        style: TextStyle(
                          fontSize: 10,
                          fontFamily: 'Sora',
                          color: isUser ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderColor, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.purpleColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'DeepSeek yanıt hazırlıyor...',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Sora',
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: CustomTextField(
                controller: _messageController,
                hintText: 'DeepSeek AI asistanına sorun...',
                borderColor: AppColors.purpleBorderColor,
                activeBorderColor: AppColors.purpleBorderColor,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            CustomButton(
              width: 48,
              height: 48,
              borderRadius: 14,
              backgroundColor: AppColors.purpleColor,
              borderColor: AppColors.purpleBorderColor,
              borderWidth: 2,
              boxShadow: const [
                BoxShadow(
                  color: AppColors.purpleBorderColor,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
              padding: EdgeInsets.zero,
              onPressButton: () => _sendMessage(),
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
    );
  }
}
