import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/data/services/class_service.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/presentation/features/parent/taps/chat_detail_view.dart';
import 'package:lala/presentation/features/teacher/views/teacher_ai_chat_view.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/teacher_ai_chat_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

typedef _ParentContactOption = ({
  String parentUid,
  String parentName,
  String studentId,
  String studentName,
  String className,
});

class TeacherMessageView extends StatefulWidget {
  const TeacherMessageView({super.key});

  @override
  State<TeacherMessageView> createState() => _TeacherMessageViewState();
}

class _TeacherMessageViewState extends State<TeacherMessageView> {
  ChatCategory _selectedCategory = ChatCategory.all;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<ChatViewModel>().listenToUserChats(user.uid);
        context.read<ClassViewModel>().loadTeacherClasses(user.uid);
        final profileVm = context.read<TeacherProfileViewModel>();
        profileVm.listenToProfile(user.uid);
        final teacher = profileVm.state.teacher;
        context.read<TeacherAiChatViewModel>().initialize(
              TeacherModel(
                uid: user.uid,
                firstName: teacher?.firstName ??
                    (user.displayName?.split(' ').first ?? 'Değerli'),
                lastName: teacher?.lastName ??
                    (user.displayName?.split(' ').skip(1).join(' ') ??
                        'Öğretmen'),
                email: user.email ?? teacher?.email ?? '',
                createdAt: teacher?.createdAt ?? DateTime.now(),
                title: teacher?.subject ?? teacher?.title,
                schoolName: teacher?.schoolName,
              ),
            );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ChatItemModel> _filteredChats(
    List<ChatItemModel> chats,
    String? currentUid,
  ) {
    final query = _searchQuery.trim().toLowerCase();
    return chats.where((chat) {
      final matchesCategory = _selectedCategory == ChatCategory.all ||
          chat.category == _selectedCategory;
      if (!matchesCategory) return false;
      if (query.isEmpty) return true;

      final title = chat.displayTitleFor(currentUid).toLowerCase();
      final subtitle = chat.displaySubtitleFor(currentUid).toLowerCase();
      final lastMsg = chat.lastMessage.toLowerCase();
      return title.contains(query) ||
          subtitle.contains(query) ||
          lastMsg.contains(query);
    }).toList();
  }

  Future<List<_ParentContactOption>> _loadLinkedParentsForClasses(
    List<ClassModel> classes,
    ClassService classService,
    ProfileService profileService,
  ) async {
    final contacts = <_ParentContactOption>[];
    final seenKeys = <String>{};

    for (final cls in classes) {
      try {
        final students = await classService.getStudentsForClass(cls.id);
        for (final student in students) {
          for (final parentUid in student.parentUids) {
            if (parentUid.isEmpty) continue;
            final dedupKey = '$parentUid|${student.uid}';
            if (seenKeys.contains(dedupKey)) continue;
            seenKeys.add(dedupKey);

            var parentName = '${student.fullName} Velisi';
            try {
              final parentProfile =
                  await profileService.getParentProfile(parentUid);
              if (parentProfile != null && parentProfile.fullName.isNotEmpty) {
                parentName = parentProfile.fullName;
              }
            } catch (_) {}

            contacts.add((
              parentUid: parentUid,
              parentName: parentName,
              studentId: student.uid,
              studentName: student.fullName,
              className: cls.name,
            ));
          }
        }
      } catch (_) {}
    }

    return contacts;
  }

  Future<void> _showStartChatBottomSheet(BuildContext context) async {
    final classVm = context.read<ClassViewModel>();
    final teacherVm = context.read<TeacherProfileViewModel>();
    final classService = context.read<ClassService>();
    final profileService = context.read<ProfileService>();
    final user = FirebaseAuth.instance.currentUser;

    final classes = classVm.state.classes;
    final teacher = teacherVm.state.teacher;
    final teacherName = teacherVm.state.displayName.isNotEmpty
        ? teacherVm.state.displayName
        : 'Öğretmen';
    final teacherBranch = teacher?.subject ?? teacher?.title;

    final contacts = await _loadLinkedParentsForClasses(
      classes,
      classService,
      profileService,
    );

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return Container(
          height: MediaQuery.of(bottomSheetContext).size.height * 0.65,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: AppColors.scaffoldColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Yeni Mesaj Başlat (Veli Rehberi)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(bottomSheetContext),
                    child: SvgPicture.asset(
                      AppAssets.cancelIcon,
                      width: 28,
                      height: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (contacts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderColor, width: 2),
                  ),
                  child: const Center(
                    child: Text(
                      'Sınıflarınızda henüz davet koduyla öğrencisine bağlanmış veli bulunmuyor.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        fontFamily: 'Sora',
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: contacts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      final contact = contacts[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.borderColor,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    contact.parentName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Sora',
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${contact.studentName} Velisi · ${contact.className}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'Sora',
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            CustomButton(
                              minimumSize: const Size(0, 32),
                              borderRadius: 12,
                              borderColor: AppColors.purpleBorderColor,
                              borderWidth: 1.5,
                              backgroundColor: AppColors.purpleColor,
                              onPressButton: () async {
                                if (user == null) return;
                                Navigator.pop(bottomSheetContext);
                                final chat = await context
                                    .read<ChatViewModel>()
                                    .createOrGetIndividualChat(
                                      teacherUid: user.uid,
                                      teacherName: teacherName,
                                      teacherBranch: teacherBranch,
                                      parentUid: contact.parentUid,
                                      parentName: contact.parentName,
                                      studentId: contact.studentId,
                                      studentName: contact.studentName,
                                      className: contact.className,
                                    );

                                if (context.mounted) {
                                  if (chat != null) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ChatDetailView(chatItem: chat),
                                      ),
                                    );
                                  } else {
                                    final errorMsg = context
                                        .read<ChatViewModel>()
                                        .state
                                        .localizedErrorMessage;
                                    CommonMessageBar.showError(
                                      context,
                                      errorMsg ??
                                          'Sohbet başlatılırken bir sorun oluştu.',
                                    );
                                  }
                                }
                              },
                              child: const Text(
                                'Sohbet Et',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final chatVm = context.watch<ChatViewModel>();
    final filtered = _filteredChats(chatVm.state.chats, currentUid);

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'İletişim & Mesajlar',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    CustomButton(
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      borderRadius: 16,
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
                      vertical: 4,
                      horizontal: 14,
                      onPressButton: () => _showStartChatBottomSheet(context),
                      child: const Text(
                        '+ Yeni Mesaj',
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
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: CustomTextField(
                  controller: _searchController,
                  hintText: 'Veli veya mesaj ara...',
                  activeBorderColor: AppColors.purpleBorderColor,
                  borderColor: AppColors.purpleBorderColor,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SvgPicture.asset(
                      AppAssets.searchIcon,
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        AppColors.purpleColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                child: ListView(
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 2,
                    bottom: 6,
                  ),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildCategoryChip('Tümü', ChatCategory.all),
                    _buildCategoryChip('Veliler', ChatCategory.teachers),
                    _buildCategoryChip('Sınıf Grupları', ChatCategory.groups),
                    _buildCategoryChip(
                      'Okul Duyuruları',
                      ChatCategory.announcements,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildAiChatCard(),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24.0),
                        child: Column(
                          children: [
                            Image.asset(
                              AppAssets.noMessageImage,
                              width: 190,
                              height: 190,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Henüz mesajlaşmanız bulunmuyor. Üstteki "+ Yeni Mesaj" butonuna tıklayarak sınıflarınızdaki velilerle iletişim başlatabilirsiniz.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Sora',
                                color: Colors.black54,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filtered
                          .map((chat) => _buildChatItem(chat, currentUid)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, ChatCategory category) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        margin: const EdgeInsets.only(right: 8, top: 2, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.purpleBorderColor
                : AppColors.borderColor,
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.purpleBorderColor
                  : AppColors.borderColor,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: isSelected ? AppColors.purpleBorderColor : Colors.black87,
            height: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildChatItem(ChatItemModel chat, String? currentUid) {
    final displayTitle = chat.displayTitleFor(currentUid);
    final displaySubtitle = chat.displaySubtitleFor(currentUid);
    final initials = chat.avatarInitialsFor(currentUid);
    final unreadCount = chat.unreadCountFor(currentUid);

    return GestureDetector(
      onTap: () {
        if (currentUid != null) {
          context.read<ChatViewModel>().markChatAsRead(
                chatId: chat.id,
                userUid: currentUid,
              );
        }
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatDetailView(chatItem: chat),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: unreadCount > 0
                ? AppColors.activeBorderColor
                : AppColors.borderColor,
            width: unreadCount > 0 ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: unreadCount > 0
                  ? AppColors.activeBorderColor
                  : AppColors.borderColor,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _ChatAvatarWidget(chat: chat, currentUid: currentUid),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          displayTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        chat.time,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: unreadCount > 0
                              ? AppColors.secondaryColor
                              : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    displaySubtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Sora',
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Sora',
                            fontWeight: unreadCount > 0
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: unreadCount > 0
                                ? Colors.black87
                                : Colors.black54,
                          ),
                        ),
                      ),
                      if (unreadCount > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$unreadCount',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatAiTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final msgDate = DateTime(dt.year, dt.month, dt.day);

    if (msgDate == today) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    if (msgDate == yesterday) {
      return 'Dün';
    }
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}';
  }

  Widget _buildAiChatCard() {
    final aiState = context.watch<TeacherAiChatViewModel>().state;
    final lastConvMsg = aiState.latestConversationMessage;
    final hasPastConversation =
        lastConvMsg != null && lastConvMsg.id != 'welcome_1';

    final previewText = hasPastConversation
        ? (lastConvMsg.isUser
              ? 'Siz: ${lastConvMsg.text.replaceAll('\n', ' ').trim()}'
              : lastConvMsg.text.replaceAll('\n', ' ').trim())
        : 'Ödev analizi, kazanım eksikleri ve sorularınız için dokunun.';

    final badgeText = hasPastConversation
        ? _formatAiTime(lastConvMsg.timestamp)
        : 'DeepSeek AI';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const TeacherAiChatView(),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.purpleBorderColor,
            width: 2.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.purpleBorderColor,
              offset: Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.purpleColor.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.purpleBorderColor, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Image.asset(
                    AppAssets.appLogo,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Lala AI Asistanı 🤖',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        badgeText,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: AppColors.purpleBorderColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    previewText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Sora',
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatAvatarWidget extends StatefulWidget {
  const _ChatAvatarWidget({
    required this.chat,
    required this.currentUid,
  });

  final ChatItemModel chat;
  final String? currentUid;

  @override
  State<_ChatAvatarWidget> createState() => _ChatAvatarWidgetState();
}

class _ChatAvatarWidgetState extends State<_ChatAvatarWidget> {
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _resolvePhoto();
  }

  @override
  void didUpdateWidget(covariant _ChatAvatarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chat.id != widget.chat.id) {
      _resolvePhoto();
    }
  }

  Future<void> _resolvePhoto() async {
    if (widget.chat.category == ChatCategory.groups) return;
    try {
      final profileService = context.read<ProfileService>();
      final teacherUid = widget.chat.teacherUid;
      final parentUid = widget.chat.parentUid;
      final currentUid = widget.currentUid;

      String? url;
      if (teacherUid != null && teacherUid.isNotEmpty && teacherUid != currentUid) {
        final teacher = await profileService.getTeacherProfile(teacherUid);
        url = teacher?.photoUrl;
      } else if (parentUid != null && parentUid.isNotEmpty && parentUid != currentUid) {
        final parent = await profileService.getParentProfile(parentUid);
        url = parent?.photoUrl;
      } else {
        final otherUid = widget.chat.participantUids.firstWhere(
          (uid) => uid != currentUid,
          orElse: () => '',
        );
        if (otherUid.isNotEmpty) {
          final teacher = await profileService.getTeacherProfile(otherUid);
          url = teacher?.photoUrl;
          if (url == null || url.isEmpty) {
            final parent = await profileService.getParentProfile(otherUid);
            url = parent?.photoUrl;
          }
        }
      }

      if (mounted && url != null && url.trim().isNotEmpty) {
        setState(() {
          _photoUrl = url!.trim();
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isGroup = widget.chat.category == ChatCategory.groups;
    final initials = widget.chat.avatarInitialsFor(widget.currentUid);
    final hasPhoto = _photoUrl != null && _photoUrl!.isNotEmpty;

    return Stack(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isGroup ? AppColors.purpleColor : AppColors.inactiveBorder,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isGroup
                  ? AppColors.purpleBorderColor
                  : AppColors.borderColor,
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: isGroup
                ? Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Sora',
                        color: Colors.white,
                      ),
                    ),
                  )
                : (hasPhoto
                    ? Image.network(
                        _photoUrl!,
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
                      )),
          ),
        ),
        if (widget.chat.isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.approveColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
