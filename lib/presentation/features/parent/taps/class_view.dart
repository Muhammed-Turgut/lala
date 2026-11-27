import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/course_assignment_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/data/services/profile_service.dart';
import 'package:lala/presentation/features/parent/taps/chat_detail_view.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_checkbox.dart';
import 'package:lala/presentation/widgets/common/student_selector_widget.dart';
import 'package:lala/presentation/widgets/dialogs/join_class_dialog.dart';
import 'package:lala/presentation/widgets/home/instagram_gallery_post_card.dart';
import 'package:provider/provider.dart';

typedef _TeacherRosterEntry = ({
  String uid,
  String name,
  String branch,
  String meetingHours,
});

class ParentClassView extends StatefulWidget {
  const ParentClassView({super.key});

  @override
  State<ParentClassView> createState() => _ParentClassViewState();
}

class _ParentClassViewState extends State<ParentClassView> {
  String? _lastBoundClassId;
  String _lastLoadedTeacherKey = '';
  final Map<String, TeacherModel> _teacherProfilesByUid = {};

  void _ensureClassStreamsBound(
    String? classId,
    ClassModel? selectedClass,
  ) {
    if (classId == null || classId.isEmpty) return;
    if (_lastBoundClassId == classId) return;
    _lastBoundClassId = classId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ClassViewModel>().selectClass(classId);
      if (selectedClass != null) {
        context.read<CurriculumViewModel>().bindToClass(selectedClass);
      }
    });
  }

  void _ensureTeacherProfilesLoaded(
    ClassModel? selectedClass,
    List<CourseAssignmentModel> assignments,
  ) {
    final uids = <String>{};
    final classTeacherUid = selectedClass?.effectiveClassTeacherUid;
    if (classTeacherUid != null && classTeacherUid.isNotEmpty) {
      uids.add(classTeacherUid);
    }
    for (final uid in selectedClass?.teacherUids ?? const <String>[]) {
      if (uid.isNotEmpty) uids.add(uid);
    }
    for (final a in assignments) {
      if (a.hasTeacher && a.teacherUid != null) {
        uids.add(a.teacherUid!);
      }
    }

    final sorted = uids.toList()..sort();
    final key = sorted.join(',');
    if (key.isEmpty || key == _lastLoadedTeacherKey) return;
    _lastLoadedTeacherKey = key;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final profileService = context.read<ProfileService>();
      final missing = sorted
          .where((uid) => !_teacherProfilesByUid.containsKey(uid))
          .toList();
      if (missing.isEmpty) return;

      for (final uid in missing) {
        try {
          final teacher = await profileService.getTeacherProfile(uid);
          if (teacher != null) {
            _teacherProfilesByUid[uid] = teacher;
          }
        } catch (_) {}
      }
      if (mounted) setState(() {});
    });
  }

  List<_TeacherRosterEntry> _buildTeacherRoster(
    ClassModel? selectedClass,
    List<CourseAssignmentModel> assignments,
  ) {
    final assignedCoursesByUid = <String, List<String>>{};
    final assignmentNamesByUid = <String, String>{};

    for (final a in assignments) {
      if (a.hasTeacher && a.teacherUid != null) {
        final uid = a.teacherUid!;
        if (a.teacherName != null && a.teacherName!.trim().isNotEmpty) {
          assignmentNamesByUid[uid] = a.teacherName!.trim();
        }
        assignedCoursesByUid
            .putIfAbsent(uid, () => <String>[])
            .add(a.displayName);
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
    for (final uid in assignedCoursesByUid.keys) {
      if (!orderedUids.contains(uid)) {
        orderedUids.add(uid);
      }
    }

    final entries = <_TeacherRosterEntry>[];
    for (final uid in orderedUids) {
      final profile = _teacherProfilesByUid[uid];
      final name = (profile != null && profile.fullName.isNotEmpty)
          ? profile.fullName
          : (assignmentNamesByUid[uid] ?? 'Sınıf Öğretmeni');

      final isClassTeacher = selectedClass?.isClassTeacher(uid) ?? false;
      final courses = assignedCoursesByUid[uid] ?? const <String>[];
      String branch;
      if (isClassTeacher) {
        if (courses.isEmpty) {
          branch = profile?.title ?? profile?.subject ?? 'Sınıf Öğretmeni';
        } else if (courses.length > 2) {
          branch =
              'Sınıf Öğretmeni (${courses.take(2).join(", ")} +${courses.length - 2})';
        } else {
          branch = 'Sınıf Öğretmeni (${courses.join(", ")})';
        }
      } else if (courses.isNotEmpty) {
        branch = courses.length > 2
            ? '${courses.take(2).join(", ")} +${courses.length - 2} Öğretmeni'
            : '${courses.join(", ")} Öğretmeni';
      } else {
        branch = profile?.subject != null && profile!.subject!.isNotEmpty
            ? '${profile.subject!} Öğretmeni'
            : (profile?.title ?? 'Branş Öğretmeni');
      }

      final days = profile?.consultationDays?.trim() ?? '';
      final hours = profile?.consultationHours?.trim() ?? '';
      final String meetingHours;
      if (days.isNotEmpty && hours.isNotEmpty) {
        meetingHours = '$days · $hours';
      } else if (days.isNotEmpty) {
        meetingHours = days;
      } else if (hours.isNotEmpty) {
        meetingHours = hours;
      } else {
        meetingHours = 'Görüşme saati belirtilmedi';
      }

      entries.add((
        uid: uid,
        name: name,
        branch: branch,
        meetingHours: meetingHours,
      ));
    }

    return entries;
  }

  Future<void> _openTeacherChat({
    required String teacherUid,
    required String teacherName,
    required String teacherBranch,
    required StudentModel student,
    required String classLabel,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(context, 'Oturum açmış veli bulunamadı.');
      return;
    }

    final parentState = context.read<ParentProfileViewModel>().state;
    final parentName = parentState.displayName;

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
        errorMsg ?? 'Sohbet başlatılırken bir sorun oluştu.',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatDetailView(chatItem: chat),
      ),
    );
  }

  void _showAllHomeworksBottomSheet({
    required BuildContext context,
    required String classId,
    required StudentModel student,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final padBottom = MediaQuery.of(sheetContext).padding.bottom;
        return Container(
          height: MediaQuery.of(sheetContext).size.height * 0.72,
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
          child: Consumer<ClassViewModel>(
            builder: (context, classVm, _) {
              final homeworks = classVm.state.homeworks;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${student.firstName} · Tüm Sınıf Ödevleri',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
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
                  const SizedBox(height: 6),
                  const Text(
                    'Çocuğunuzun tamamladığı ödevleri işaretleyebilirsiniz. Seçiminiz öğretmen ekranına anında yansır.',
                    style: TextStyle(
                      fontSize: 12,
                      fontFamily: 'Sora',
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: homeworks.isEmpty
                        ? const Center(
                            child: Text(
                              'Bu sınıf için henüz ödev eklenmedi.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Sora',
                                color: Colors.black54,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: homeworks.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final hw = homeworks[index];
                              final isDone = hw.isCompletedFor(student.uid);
                              final courseColor =
                                  AppColors.getCourseColor(hw.courseName);

                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isDone
                                        ? AppColors.approveBorderColor
                                        : AppColors.borderColor,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: isDone
                                          ? AppColors.approveBorderColor
                                          : AppColors.borderColor,
                                      offset: const Offset(2, 2),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomCheckbox(
                                      value: isDone,
                                      size: 28,
                                      activeColor: AppColors.approveColor,
                                      onChanged: (val) {
                                        classVm.toggleStudentHomeworkCompletion(
                                          classId: classId,
                                          homeworkId: hw.id,
                                          studentUid: student.uid,
                                          isCompleted: val,
                                          studentName: student.fullName,
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: courseColor,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  hw.courseName,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                    fontFamily: 'Sora',
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                'Teslim: ${hw.dueDate}',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  fontFamily: 'Sora',
                                                  color:
                                                      AppColors.secondaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            hw.description,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              fontFamily: 'Sora',
                                              color: isDone
                                                  ? Colors.black54
                                                  : Colors.black87,
                                              decoration: isDone
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                          if (hw.pageRange != null &&
                                              hw.pageRange!.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              'Sayfa: ${hw.pageRange}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontFamily: 'Sora',
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _showFeedDetailBottomSheet({
    required BuildContext context,
    required ClassFeedModel feed,
    required StudentModel student,
    required String classLabel,
    String? fallbackTeacherUid,
  }) {
    final targetTeacherUid =
        (feed.teacherUid != null && feed.teacherUid!.isNotEmpty)
            ? feed.teacherUid
            : fallbackTeacherUid;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final padBottom = MediaQuery.of(sheetContext).padding.bottom;
        return Container(
          padding: EdgeInsets.fromLTRB(20, 20, 20, padBottom + 20),
          decoration: const BoxDecoration(
            color: AppColors.scaffoldColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            border: Border(
              top: BorderSide(color: AppColors.purpleBorderColor, width: 3),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            feed.teacherName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            '${feed.teacherBranch} · ${feed.date}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'Sora',
                              color: Colors.black54,
                            ),
                          ),
                        ],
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
                const Divider(height: 22),
                Text(
                  feed.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  feed.content,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
                if (feed.attachmentImage != null &&
                    feed.attachmentImage!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      feed.attachmentImage!,
                      height: 190,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ],
                if (targetTeacherUid != null &&
                    targetTeacherUid.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  CustomButton(
                    borderRadius: 16,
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
                    onPressButton: () {
                      Navigator.of(sheetContext).pop();
                      _openTeacherChat(
                        teacherUid: targetTeacherUid,
                        teacherName: feed.teacherName,
                        teacherBranch: feed.teacherBranch,
                        student: student,
                        classLabel: classLabel,
                      );
                    },
                    child: const Text(
                      'Bu Duyuru Hakkında Öğretmene Yaz',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final parentVm = context.watch<ParentProfileViewModel>();
    final profileState = parentVm.state;
    final classVm = context.watch<ClassViewModel>();
    final curriculumVm = context.watch<CurriculumViewModel>();

    final selectedStudent = profileState.selectedStudent;
    final selectedClassId = profileState.selectedClassId;
    final selectedClass = profileState.selectedClass;

    _ensureClassStreamsBound(selectedClassId, selectedClass);
    _ensureTeacherProfilesLoaded(
      selectedClass,
      curriculumVm.state.assignments,
    );

    final homeworks = classVm.state.homeworks;
    final feeds = classVm.state.feeds;
    final teachers = _buildTeacherRoster(
      selectedClass,
      curriculumVm.state.assignments,
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => JoinClassDialog.show(context),
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.activeBorderColor, width: 2.5),
        ),
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
        label: const Text(
          'Sınıfa Katıl',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            fontFamily: 'Sora',
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Öğrenci Seçimi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    CustomButton(
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      borderRadius: 14,
                      borderColor: AppColors.secondaryColor,
                      borderWidth: 2,
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.secondaryColor,
                      vertical: 4,
                      horizontal: 10,
                      onPressButton: () {
                        JoinClassDialog.show(context);
                      },
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            AppAssets.lockIcon,
                            width: 14,
                            height: 14,
                            colorFilter: const ColorFilter.mode(
                              AppColors.secondaryColor,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Davet Kodu Gir',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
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
              if (profileState.isChildrenLoading &&
                  profileState.children.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.secondaryColor,
                    ),
                  ),
                )
              else if (selectedStudent == null)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildNoStudentCard(context),
                )
              else ...[
                StudentSelectorWidget(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  students: profileState.selectorItems,
                  selectedIndex: profileState.safeSelectedIndex,
                  onStudentSelected: (index) {
                    parentVm.selectStudent(index);
                  },
                ),
                const SizedBox(height: 16),

                // Karatahta Ödev Panosu
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildClassBlackBoard(
                    student: selectedStudent,
                    gradeName:
                        profileState.formatStudentClassLabel(selectedStudent),
                    homeworks: homeworks,
                    onViewAll: selectedClassId != null
                        ? () => _showAllHomeworksBottomSheet(
                              context: context,
                              classId: selectedClassId,
                              student: selectedStudent,
                            )
                        : null,
                  ),
                ),
                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sınıf Duyuruları Akışı
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Sınıf Duyuruları & Ödev Akışı',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            '${feeds.length} Paylaşım',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Sora',
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (feeds.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.borderColor,
                              width: 2,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'Bu sınıf için henüz duyuru paylaşılmadı.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Sora',
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        )
                      else
                        ...feeds.map(
                          (feed) => _buildFeedItem(
                            feed: feed,
                            onInspect: () => _showFeedDetailBottomSheet(
                              context: context,
                              feed: feed,
                              student: selectedStudent,
                              classLabel: profileState
                                  .formatStudentClassLabel(selectedStudent),
                              fallbackTeacherUid:
                                  selectedClass?.effectiveClassTeacherUid,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Sınıf Fotoğraf Galerisi
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Sınıf Fotoğraf Galerisi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            '${classVm.state.gallery.length} Gönderi',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Sora',
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (classVm.state.gallery.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.borderColor,
                              width: 2,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'Bu sınıf için henüz fotoğraf paylaşılmadı.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black54,
                                fontFamily: 'Sora',
                              ),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 380,
                          child: ListView.separated(
                            clipBehavior: Clip.none,
                            scrollDirection: Axis.horizontal,
                            itemCount: classVm.state.gallery.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final item = classVm.state.gallery[index];
                              return SizedBox(
                                width: 320,
                                child: InstagramGalleryPostCard(item: item),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Sınıf ve Branş Öğretmenleri Kadrosu
                      const Text(
                        'Sınıf ve Branş Öğretmenleri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (teachers.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.borderColor,
                              width: 2,
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'Bu sınıfa atanmış öğretmen bilgisi bekleniyor.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Sora',
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        )
                      else
                        ...teachers.map(
                          (t) => _buildTeacherCard(
                            name: t.name,
                            branch: t.branch,
                            meetingHours: t.meetingHours,
                            onSendMessage: () => _openTeacherChat(
                              teacherUid: t.uid,
                              teacherName: t.name,
                              teacherBranch: t.branch,
                              student: selectedStudent,
                              classLabel: profileState
                                  .formatStudentClassLabel(selectedStudent),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoStudentCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.activeBorderColor, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.activeBorderColor,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            AppAssets.classIcon,
            width: 38,
            height: 38,
            colorFilter: const ColorFilter.mode(
              AppColors.secondaryColor,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Sınıf Akışı İçin Öğrenci Bağlayın',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFamily: 'Sora',
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Karatahta ödevlerini, duyuruları, fotoğraf galerisini ve öğretmen kadrosunu görmek için sınıf davet kodunu girin.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Sora',
              color: Colors.black54,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          CustomButton(
            borderRadius: 16,
            borderColor: AppColors.activeBorderColor,
            borderWidth: 2,
            backgroundColor: AppColors.secondaryColor,
            boxShadow: const [
              BoxShadow(
                color: AppColors.activeBorderColor,
                offset: Offset(3, 3),
                blurRadius: 0,
              ),
            ],
            onPressButton: () {
              JoinClassDialog.show(context);
            },
            child: const Text(
              'Davet Kodu İle Bağlan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontFamily: 'Sora',
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassBlackBoard({
    required StudentModel student,
    required String gradeName,
    required List<ClassHomeworkModel> homeworks,
    required VoidCallback? onViewAll,
  }) {
    final displayedHomeworks = homeworks.take(2).toList();

    return SizedBox(
      width: double.infinity,
      height: 250,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(AppAssets.blackboardImage, fit: BoxFit.fill),
          ),
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.scaffoldColor,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          gradeName.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: AppColors.scaffoldColor,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        student.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white30, height: 12),
                const Text(
                  'GÜNÜN ÖDEVLERİ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                if (displayedHomeworks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Text(
                        'Bugün için ödev bulunmuyor!',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  )
                else
                  ...displayedHomeworks.map((hw) {
                    final isDone = hw.isCompletedFor(student.uid);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isDone ? '✓ ' : '• ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDone
                                  ? AppColors.approveColor
                                  : AppColors.scaffoldColor,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hw.courseName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: isDone
                                        ? Colors.white60
                                        : AppColors.scaffoldColor,
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: Colors.white60,
                                  ),
                                ),
                                Text(
                                  hw.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Sora',
                                    color: isDone
                                        ? Colors.white38
                                        : Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              hw.dueDate,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Sora',
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CustomButton(
                      minimumSize: const Size(160, 32),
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
                      horizontal: 16,
                      onPressButton: onViewAll,
                      child: Text(
                        homeworks.isNotEmpty
                            ? 'Tüm Ödevleri Gör (${homeworks.length})'
                            : 'Tüm Ödevleri Gör',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedItem({
    required ClassFeedModel feed,
    required VoidCallback onInspect,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.purpleBorderColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.purpleBorderColor,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feed.teacherName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                      ),
                    ),
                    Text(
                      feed.teacherBranch,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontFamily: 'Sora',
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                feed.date,
                style: const TextStyle(
                  fontSize: 11,
                  fontFamily: 'Sora',
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Text(
            feed.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFamily: 'Sora',
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            feed.content,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              fontFamily: 'Sora',
              color: Colors.black87,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sınıf Duyurusu',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Sora',
                  color: AppColors.purpleColor,
                ),
              ),
              CustomButton(
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                borderRadius: 20,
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
                vertical: 2,
                horizontal: 12,
                onPressButton: onInspect,
                child: const Text(
                  'İncele / Soru Sor',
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
        ],
      ),
    );
  }

  Widget _buildTeacherCard({
    required String name,
    required String branch,
    required String meetingHours,
    required VoidCallback onSendMessage,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.borderColor,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                  ),
                ),
                Text(
                  branch,
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'Sora',
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Görüşme: $meetingHours',
                  style: const TextStyle(
                    fontSize: 11,
                    fontFamily: 'Sora',
                    color: AppColors.secondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CustomButton(
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            borderRadius: 16,
            borderColor: AppColors.activeBorderColor,
            borderWidth: 2,
            backgroundColor: AppColors.secondaryColor,
            vertical: 4,
            horizontal: 12,
            onPressButton: onSendMessage,
            child: const Text(
              'Mesaj Gönder',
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
    );
  }
}
