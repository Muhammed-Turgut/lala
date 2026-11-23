import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_attendance_view.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_classes_view.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_main_view.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_message_view.dart';
import 'package:lala/presentation/features/teacher/taps/teacher_profile_view.dart';
import 'package:lala/presentation/widgets/home/custom_bottom_nav_bar.dart';

class TeacherHomeView extends StatefulWidget {
  const TeacherHomeView({super.key});

  @override
  State<TeacherHomeView> createState() => _TeacherHomeViewState();
}

class _TeacherHomeViewState extends State<TeacherHomeView> {
  int _currentIndex = 0;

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
  Widget build(BuildContext context) {
    final safeIndex = _currentIndex < _teacherPages.length
        ? _currentIndex
        : _teacherPages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: IndexedStack(index: safeIndex, children: _teacherPages),
      bottomNavigationBar: CustomBottomNavBar(
        items: _teacherNavItems,
        currentIndex: safeIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
