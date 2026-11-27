import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/presentation/features/parent/taps/class_view.dart';
import 'package:lala/presentation/features/parent/taps/learn_view.dart';
import 'package:lala/presentation/features/parent/taps/main_view.dart';
import 'package:lala/presentation/features/parent/taps/message_view.dart';
import 'package:lala/presentation/features/parent/taps/profile_view.dart';
import 'package:lala/presentation/view_models/attendance_view_model.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/notification_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/views/notification_view.dart';
import 'package:lala/presentation/widgets/home/custom_bottom_nav_bar.dart';
import 'package:provider/provider.dart';

class ParentHomeView extends StatefulWidget {
  const ParentHomeView({super.key});

  @override
  State<ParentHomeView> createState() => _ParentHomeViewState();
}

class _ParentHomeViewState extends State<ParentHomeView> {
  String _lastSyncedContextKey = '';
  StreamSubscription<AppNotificationModel>? _notificationTapSub;

  static const _parentNavItems = [
    BottomNavItem(label: 'Ana Sayfa', svgAsset: AppAssets.homeIcon),
    BottomNavItem(label: 'Öğrenme', svgAsset: AppAssets.learnIcon),
    BottomNavItem(label: 'Sınıf', svgAsset: AppAssets.classIcon),
    BottomNavItem(label: 'Mesajlar', svgAsset: AppAssets.messageIcon),
    BottomNavItem(label: 'Profil', svgAsset: AppAssets.profileIcon),
  ];

  static const _parentPages = [
    ParentMainView(),
    ParentLearnView(),
    ParentClassView(),
    ParentMessageView(),
    ParentProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final parentVm = context.read<ParentProfileViewModel>();
        final notificationVm = context.read<NotificationViewModel>();

        parentVm.initialize(user.uid);
        context.read<ChatViewModel>().listenToUserChats(user.uid);
        notificationVm.bindUser(
          uid: user.uid,
          role: NotificationRecipientRole.parent,
          parentPrefs: parentVm.state.preferences,
        );

        _notificationTapSub?.cancel();
        _notificationTapSub = notificationVm.onNotificationTap.listen((item) {
          if (!mounted) return;
          NotificationDeepLinker.navigateForNotification(context, item);
        });
      }
    });
  }

  @override
  void dispose() {
    _notificationTapSub?.cancel();
    super.dispose();
  }

  void _syncSelectedStudentStreams(
    ParentProfileState profileState,
    ScheduleState scheduleState,
  ) {
    final notificationVm = context.read<NotificationViewModel>();
    notificationVm.updateParentPreferences(profileState.preferences);

    final student = profileState.selectedStudent;
    final classId = profileState.selectedClassId ?? '';
    final selectedClass = profileState.selectedClass;

    // Akıllı Çanta yerel zamanlayıcısını ders programı ve şalter durumuyla senkronla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<NotificationViewModel>().syncSmartBagSchedule(
            enabled:
                profileState.preferences.smartBagNotification && student != null,
            studentName: student?.firstName ?? '',
            scheduleItems: scheduleState.items,
            classId: classId,
          );
    });

    final syncKey = '${student?.uid ?? ''}|$classId|${selectedClass?.id ?? ''}';
    if (syncKey == _lastSyncedContextKey) return;
    _lastSyncedContextKey = syncKey;

    if (student == null || classId.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ClassViewModel>().selectClass(classId);
      context.read<ScheduleViewModel>().listenToClassSchedule(classId);
      context.read<AttendanceViewModel>().listenToStudentAttendanceOnDate(
            classId: classId,
            date: AttendanceViewModel.todayIsoDate(),
            studentId: student.uid,
          );
      if (selectedClass != null) {
        context.read<CurriculumViewModel>().bindToClass(selectedClass);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final parentVm = context.watch<ParentProfileViewModel>();
    final scheduleVm = context.watch<ScheduleViewModel>();
    _syncSelectedStudentStreams(parentVm.state, scheduleVm.state);

    final currentIndex = parentVm.state.currentTabIndex;
    final safeIndex = currentIndex < _parentPages.length
        ? currentIndex
        : _parentPages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: IndexedStack(index: safeIndex, children: _parentPages),
      bottomNavigationBar: CustomBottomNavBar(
        items: _parentNavItems,
        currentIndex: safeIndex,
        onTap: (index) {
          parentVm.setTabIndex(index);
        },
      ),
    );
  }
}
