import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/app_notification_model.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_attendance_view.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_classes_view.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_main_view.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_message_view.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_profile_view.dart';
import 'package:lala/presentation/view_models/chat_view_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/notification_view_model.dart';
import 'package:lala/presentation/view_models/schedule_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/views/notification_view.dart';
import 'package:lala/presentation/widgets/home/custom_bottom_nav_bar.dart';
import 'package:provider/provider.dart';

class TeacherHomeView extends StatefulWidget {
  const TeacherHomeView({super.key});

  @override
  State<TeacherHomeView> createState() => _TeacherHomeViewState();
}

class _TeacherHomeViewState extends State<TeacherHomeView> {
  StreamSubscription<AppNotificationModel>? _notificationTapSub;

  static const _teacherNavItems = [
    BottomNavItem(label: 'Ana Sayfa', svgAsset: AppAssets.homeIcon),
    BottomNavItem(label: 'Sınıflarım', svgAsset: AppAssets.classIcon),
    BottomNavItem(label: 'Yoklama', svgAsset: AppAssets.userCheckIcon),
    BottomNavItem(label: 'Mesajlar', svgAsset: AppAssets.messageIcon),
    BottomNavItem(label: 'Profil', svgAsset: AppAssets.profileIcon),
  ];

  static const _teacherPages = [
    TeacherMainView(),
    TeacherClassesView(),
    TeacherAttendanceView(),
    TeacherMessageView(),
    TeacherProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final teacherVm = context.read<TeacherProfileViewModel>();
        final notificationVm = context.read<NotificationViewModel>();

        teacherVm.listenToProfile(user.uid);
        context.read<ClassViewModel>().loadTeacherClasses(user.uid);
        context.read<ScheduleViewModel>().listenToTeacherSchedule(user.uid);
        context.read<ChatViewModel>().listenToUserChats(user.uid);

        notificationVm.bindUser(
          uid: user.uid,
          role: NotificationRecipientRole.teacher,
          teacherPrefs: teacherVm.state.preferences,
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

  @override
  Widget build(BuildContext context) {
    final teacherVm = context.watch<TeacherProfileViewModel>();
    final scheduleVm = context.watch<ScheduleViewModel>();
    final prefs = teacherVm.state.preferences;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notificationVm = context.read<NotificationViewModel>();
      notificationVm.updateTeacherPreferences(prefs);
      notificationVm.syncTeacherLessonSchedule(
        enabled: prefs.lessonReminderEnabled,
        scheduleItems: scheduleVm.state.items,
      );
    });

    final currentIndex = teacherVm.state.currentTabIndex;
    final safeIndex = currentIndex < _teacherPages.length
        ? currentIndex
        : _teacherPages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: IndexedStack(index: safeIndex, children: _teacherPages),
      bottomNavigationBar: CustomBottomNavBar(
        items: _teacherNavItems,
        currentIndex: safeIndex,
        onTap: (index) {
          teacherVm.setTabIndex(index);
        },
      ),
    );
  }
}
