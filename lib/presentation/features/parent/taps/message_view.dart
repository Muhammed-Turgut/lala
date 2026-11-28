import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/course_assignment_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/presentation/features/parent/taps/chat_detail_view.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:lala/presentation/widgets/dialogs/join_class_dialog.dart';
import 'package:provider/provider.dart';

class ParentMessageView extends StatefulWidget {
  const ParentMessageView({super.key});

  @override
  State<ParentMessageView> createState() => _ParentMessageViewState();
}

class _ParentMessageViewState extends State<ParentMessageView> {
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
        context.read<ParentProfileViewModel>().initialize(user.uid);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ChatItemModel> _filterChats(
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

  Future<void> _showStartTeacherChatSheet(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(context, 'Oturum açmış veli bulunamadı.');
      return;
    }

    final parentVm = context.read<ParentProfileViewModel>();
    final profileState = parentVm.state;
    final selectedStudent = profileState.selectedStudent;
    final selectedClass = profileState.selectedClass;

    if (selectedStudent == null) {
      JoinClassDialog.show(context);
      return;
    }

    final curriculumAssignments =
        context.read<CurriculumViewModel>().state.assignments;
    final profileService = context.read<ProfileService>();

    final teacherOptions = await _resolveTeachersForSheet(
      selectedClass: selectedClass,
      assignments: curriculumAssignments,
      profileService: profileService,
    );

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final padBottom = MediaQuery.of(sheetContext).padding.bottom;
        return Container(
          height: MediaQuery.of(sheetContext).size.height * 0.62,
          padding: EdgeInsets.fromLTRB(20, 20, 20, padBottom + 16),
          decoration: const BoxDecoration(
            color: AppColors.scaffoldColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: Border(
              top: BorderSide(color: AppColors.secondaryColor, width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${selectedStudent.firstName} · Öğretmene Mesaj Gönder',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(sheetContext).pop(),
                    child: SvgPicture.asset(
                      AppAssets.cancelIcon,
                      width: 24,
                      height: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (teacherOptions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderColor, width: 2),
                  ),
                  child: const Text(
                    'Bu sınıfa henüz atanmış öğretmen bulunmuyor.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Sora',
                      color: Colors.black54,
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: teacherOptions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, index) {
                      final option = teacherOptions[index];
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
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    option.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Sora',
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    option.branch,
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
                            CustomButton(
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              borderRadius: 14,
                              borderColor: AppColors.activeBorderColor,
                              borderWidth: 2,
                              backgroundColor: AppColors.secondaryColor,
                              vertical: 4,
                              horizontal: 12,
                              onPressButton: () async {
                                Navigator.of(sheetContext).pop();
                                await _startChatWithTeacher(
                                  teacherUid: option.uid,
                                  teacherName: option.name,
                                  teacherBranch: option.branch,
                                  student: selectedStudent,
                                  classLabel: profileState
                                      .formatStudentClassLabel(selectedStudent),
                                );
                              },
                              child: const Text(
                                'Sohbet Aç',
                                style: TextStyle(
                                  fontSize: 12,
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

  Future<List<({String uid, String name, String branch})>>
      _resolveTeachersForSheet({
    required ClassModel? selectedClass,
    required List<CourseAssignmentModel> assignments,
    required ProfileService profileService,
  }) async {
    final coursesByUid = <String, List<String>>{};
    final namesByUid = <String, String>{};

    for (final a in assignments) {
      if (a.hasTeacher && a.teacherUid != null) {
        final uid = a.teacherUid!;
        if (a.teacherName != null && a.teacherName!.trim().isNotEmpty) {
          namesByUid[uid] = a.teacherName!.trim();
        }
        coursesByUid.putIfAbsent(uid, () => <String>[]).add(a.displayName);
      }
    }

    final orderedUids = <String>[];
    final classTeacherUid = selectedClass?.effectiveClassTeacherUid;
    if (classTeacherUid != null && classTeacherUid.isNotEmpty) {
      orderedUids.add(classTeacherUid);
    }
    for (final uid in selectedClass?.teacherUids ?? const <String>[]) {
      if (uid.isNotEmpty && !orderedUids.contains(uid)) {
        orderedUids.add(uid);
      }
    }
    for (final uid in coursesByUid.keys) {
      if (!orderedUids.contains(uid)) {
        orderedUids.add(uid);
      }
    }

    final result = <({String uid, String name, String branch})>[];
    for (final uid in orderedUids) {
      String? fetchedName;
      String? fetchedSubject;
      try {
        final profile = await profileService.getTeacherProfile(uid);
        if (profile != null) {
          if (profile.fullName.isNotEmpty) fetchedName = profile.fullName;
          fetchedSubject = profile.subject ?? profile.title;
        }
      } catch (_) {}

      final isClassTeacher = selectedClass?.isClassTeacher(uid) ?? false;
      final courses = coursesByUid[uid] ?? const <String>[];
      final String branch;
      if (isClassTeacher) {
        branch = 'Sınıf Öğretmeni';
      } else if (courses.isNotEmpty) {
        branch = '${courses.take(2).join(", ")} Öğretmeni';
      } else {
        branch = fetchedSubject ?? 'Branş Öğretmeni';
      }

      result.add((
        uid: uid,
        name: fetchedName ?? namesByUid[uid] ?? 'Sınıf Öğretmeni',
        branch: branch,
      ));
    }
    return result;
  }

  Future<void> _startChatWithTeacher({
    required String teacherUid,
    required String teacherName,
    required String teacherBranch,
    required StudentModel student,
    required String classLabel,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final parentName = context.read<ParentProfileViewModel>().state.displayName;
    final chat = await context.read<ChatViewModel>().createOrGetIndividualChat(
          teacherUid: teacherUid,
          teacherName: teacherName,
          teacherBranch: teacherBranch,
          parentUid: user.uid,
          parentName: parentName,
          studentId: student.uid,
          studentName: student.fullName,
          className: classLabel,
        );

    if (!mounted) return;
    if (chat == null) {
      final errorMsg =
          context.read<ChatViewModel>().state.localizedErrorMessage;
      CommonMessageBar.showError(
        context,
        errorMsg ?? 'Sohbet başlatılırken bir sorun oluştu. Lütfen tekrar deneyin.',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatDetailView(chatItem: chat),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final chatVm = context.watch<ChatViewModel>();
    final filteredChats = _filterChats(chatVm.state.chats, user?.uid);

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
                      onPressButton: () => _showStartTeacherChatSheet(context),
                      child: const Text(
                        '+ Öğretmene Yaz',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: CustomTextField(
                controller: _searchController,
                hintText: 'Öğretmen veya mesaj ara...',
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCategoryChip('Tümü', ChatCategory.all),
                  _buildCategoryChip('Öğretmenler', ChatCategory.teachers),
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
                  if (chatVm.state.isLoading && filteredChats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.secondaryColor,
                        ),
                      ),
                    )
                  else if (filteredChats.isEmpty)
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
                            'Henüz mesajlaşmanız bulunmuyor.\nSağ üstteki "+ Öğretmene Yaz" butonuyla sınıf veya branş öğretmenleriyle iletişime geçebilirsiniz.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Sora',
                              color: Colors.black54,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filteredChats
                        .map((chat) => _buildChatItem(chat, user?.uid)),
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
        if (currentUid != null && currentUid.isNotEmpty) {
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
