import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/presentation/view_models/attendance_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_notification_icon.dart';
import 'package:lala/presentation/widgets/dialogs/join_class_dialog.dart';
import 'package:lala/presentation/widgets/home/schedule_section_widget.dart';
import 'package:provider/provider.dart';

class ParentMainView extends StatefulWidget {
  const ParentMainView({super.key});

  @override
  State<ParentMainView> createState() => _ParentMainViewState();
}

class _ParentMainViewState extends State<ParentMainView> {
  final PageController _postPageController = PageController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _scheduleSectionKey = GlobalKey();
  Timer? _postTimer;
  int _currentPostIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<ParentProfileViewModel>().initialize(user.uid);
      }
    });

    _postTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_postPageController.hasClients) return;
      final nextIndex = (_currentPostIndex + 1) % 2;
      _postPageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _postTimer?.cancel();
    _postPageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSchedule() {
    final ctx = _scheduleSectionKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else if (_scrollController.hasClients) {
      _scrollController.animateTo(
        300,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  String _formatAttendanceStatus(AttendanceRecordModel? record) {
    if (record == null) return 'Yoklama henüz alınmadı';
    switch (record.status) {
      case AttendanceStatus.present:
        return 'Bugün derste (VAR)';
      case AttendanceStatus.absent:
        return 'Bugün devamsız (YOK)';
      case AttendanceStatus.excused:
        return 'Bugün izinli';
    }
  }

  List<
      ({
        String title,
        String description,
        String image,
        String buttonLabel,
        VoidCallback onTap,
      })> _buildDynamicPosts({
    required ParentProfileState profileState,
    required ScheduleState scheduleState,
    required AttendanceState attendanceState,
    required ClassState classState,
  }) {
    final student = profileState.selectedStudent;

    if (student == null) {
      return [
        (
          title: 'Sınıfa Bağlanın',
          description:
              'Öğretmeninizin verdiği davet kodu ile çocuğunuzun sınıfına hemen bağlanabilirsiniz.',
          image: AppAssets.clockImage,
          buttonLabel: 'Davet Kodu Gir',
          onTap: () {
            JoinClassDialog.show(context);
          },
        ),
        (
          title: 'Duyuru & Ödev Takibi',
          description:
              'Sınıfa bağlandığınızda duyurular, ödevler ve ders programı anında burada görünür.',
          image: AppAssets.megaphoneImage,
          buttonLabel: 'Sınıfıma Git',
          onTap: () {
            context.read<ParentProfileViewModel>().setTabIndex(2);
          },
        ),
      ];
    }

    final weekdayIndex = DateTime.now().weekday - 1;
    final todayLessons = (weekdayIndex >= 0 && weekdayIndex <= 4)
        ? scheduleState.items
            .where((item) => item.dayIndex == weekdayIndex)
            .length
        : 0;
    final attendanceSummary =
        _formatAttendanceStatus(attendanceState.todayStudentRecord);
    final scheduleDescription = todayLessons > 0
        ? '$attendanceSummary · Bugün programda $todayLessons ders yer alıyor.'
        : '$attendanceSummary · Haftalık ders saatlerini aşağıdan inceleyebilirsiniz.';

    final feeds = classState.feeds;
    final pendingHomeworkCount = classState.homeworks
        .where((hw) => !hw.isCompletedFor(student.uid))
        .length;
    final String classSummaryDescription;
    if (feeds.isNotEmpty) {
      classSummaryDescription =
          'Son duyuru: "${feeds.first.title}" · $pendingHomeworkCount ödev kaydı bulunuyor.';
    } else if (pendingHomeworkCount > 0) {
      classSummaryDescription =
          'Sınıf panosunda takip edebileceğiniz $pendingHomeworkCount ödev kaydı bulunuyor.';
    } else {
      classSummaryDescription =
          'Öğretmeninizin paylaştığı duyuru, ödev ve etkinlik fotoğraflarını görüntüleyin.';
    }

    return [
      (
        title: '${student.firstName} · Günlük Durum',
        description: scheduleDescription,
        image: AppAssets.clockImage,
        buttonLabel: 'Programı İncele',
        onTap: _scrollToSchedule,
      ),
      (
        title: 'Duyurular & Ödevler',
        description: classSummaryDescription,
        image: AppAssets.megaphoneImage,
        buttonLabel: 'Duyuruları Gör',
        onTap: () {
          context.read<ParentProfileViewModel>().setTabIndex(2);
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final profileState = context.watch<ParentProfileViewModel>().state;
    final scheduleState = context.watch<ScheduleViewModel>().state;
    final attendanceState = context.watch<AttendanceViewModel>().state;
    final classState = context.watch<ClassViewModel>().state;

    final posts = _buildDynamicPosts(
      profileState: profileState,
      scheduleState: scheduleState,
      attendanceState: attendanceState,
      classState: classState,
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderField(profileState, posts),
            const SizedBox(height: 20),
            Padding(
              key: _scheduleSectionKey,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: const ScheduleSectionWidget(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderField(
    ParentProfileState profileState,
    List<
            ({
              String title,
              String description,
              String image,
              String buttonLabel,
              VoidCallback onTap,
            })>
        posts,
  ) {
    return Container(
      width: double.infinity,
      height: 330,
      decoration: const BoxDecoration(
        color: AppColors.secondaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        border: Border(
          bottom: BorderSide(color: AppColors.activeBorderColor, width: 4),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: 0,
            top: -42,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.activeBorderColor.withAlpha(76),
                borderRadius: const BorderRadius.all(Radius.circular(100)),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: -54,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.activeBorderColor.withAlpha(76),
                borderRadius: const BorderRadius.all(Radius.circular(100)),
              ),
            ),
          ),
          Positioned(
            left: 0,
            bottom: -54,
            child: Container(
              width: 164,
              height: 164,
              decoration: BoxDecoration(
                color: AppColors.activeBorderColor.withAlpha(76),
                borderRadius: const BorderRadius.all(Radius.circular(100)),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 42,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeaderMainBar(profileState),
                const SizedBox(height: 12),
                _buildTravelPosts(posts),
                const SizedBox(height: 8),
                _buildPostIndicators(posts.length),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderMainBar(ParentProfileState profileState) {
    final user = FirebaseAuth.instance.currentUser;
    final parent = profileState.parent;
    final photoUrl = (parent?.photoUrl != null && parent!.photoUrl!.trim().isNotEmpty)
        ? parent.photoUrl!.trim()
        : user?.photoURL;
    final hasPhoto = photoUrl != null && photoUrl.trim().isNotEmpty;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Image.asset(AppAssets.parentModeImage, width: 42),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => context.push('/parent_edit_profile'),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.inactiveBorder,
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.white,
                        offset: Offset(2, 1),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: hasPhoto
                        ? Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: SvgPicture.asset(AppAssets.defaultUserIcon),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: SvgPicture.asset(AppAssets.defaultUserIcon),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamlar, iyi günler',
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: 'Sora',
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profileState.firstName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontFamily: 'Sora',
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        CustomNotificationIcon(
          onTap: () {
            context.push('/notification_view');
          },
        ),
      ],
    );
  }

  Widget _buildTravelPosts(
    List<
            ({
              String title,
              String description,
              String image,
              String buttonLabel,
              VoidCallback onTap,
            })>
        posts,
  ) {
    return SizedBox(
      height: 158,
      child: PageView.builder(
        controller: _postPageController,
        clipBehavior: Clip.none,
        itemCount: posts.length,
        onPageChanged: (index) {
          setState(() {
            _currentPostIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final post = posts[index];
          return Padding(
            padding: const EdgeInsets.all(4),
            child: _buildTravelPost(
              title: post.title,
              description: post.description,
              imageAsset: post.image,
              buttonLabel: post.buttonLabel,
              onTap: post.onTap,
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostIndicators(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == _currentPostIndex;
        return GestureDetector(
          onTap: () {
            _postPageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isActive ? 24 : 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: isActive ? 1 : 0.6),
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.activeBorderColor,
                    offset: Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTravelPost({
    required String title,
    required String description,
    required String imageAsset,
    required String buttonLabel,
    required VoidCallback onTap,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: Border.all(color: AppColors.purpleBorderColor, width: 3),
            boxShadow: const [
              BoxShadow(
                color: AppColors.purpleBorderColor,
                offset: Offset(2, 2),
                blurRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontFamily: 'Sora',
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                            height: 1.2,
                          ),
                        ),
                      ),
                      CustomButton(
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.purpleBorderColor,
                            blurRadius: 0,
                            offset: Offset(3, 3),
                          ),
                        ],
                        width: double.infinity,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        borderRadius: 32,
                        borderColor: AppColors.purpleBorderColor,
                        borderWidth: 2,
                        backgroundColor: AppColors.purpleColor,
                        vertical: 2,
                        onPressButton: onTap,
                        child: Text(
                          buttonLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontFamily: 'Sora',
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  imageAsset,
                  width: 112,
                  height: 112,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: -10,
          left: -8,
          child: Image.asset(
            AppAssets.megaphoneImage,
            width: 90,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}
