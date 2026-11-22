import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/features/parent/taps/class_view.dart';
import 'package:lala/presentation/features/parent/taps/main_view.dart';
import 'package:lala/presentation/features/parent/taps/message_view.dart';
import 'package:lala/presentation/features/parent/taps/profile_view.dart';
import 'package:lala/presentation/widgets/home/custom_bottom_nav_bar.dart';

class TeacherHomeView extends StatefulWidget {
  const TeacherHomeView({super.key});

  @override
  State<TeacherHomeView> createState() => _TeacherHomeViewState();
}

class _TeacherHomeViewState extends State<TeacherHomeView> {
  int _currentIndex = 0;

  static const _teacherNavItems = [
    BottomNavItem(label: 'Özet', svgAsset: AppAssets.homeIcon),
    BottomNavItem(label: 'Sınıflarım', svgAsset: AppAssets.classIcon),
    BottomNavItem(label: 'Yoklama', svgAsset: AppAssets.learnIcon),
    BottomNavItem(label: 'İletişim', svgAsset: AppAssets.messageIcon),
    BottomNavItem(label: 'Diğer', svgAsset: AppAssets.profileIcon),
  ];

  static const _teacherPages = [
    ParentMainView(),
    ParentClassView(),
    ParentClassView(), // Yoklama için geçici olarak placeholder
    ParentMessageView(),
    ParentProfileView(),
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
