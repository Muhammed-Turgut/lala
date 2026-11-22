import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/features/parent/taps/class_view.dart';
import 'package:lala/presentation/features/parent/taps/learn_view.dart';
import 'package:lala/presentation/features/parent/taps/main_view.dart';
import 'package:lala/presentation/features/parent/taps/message_view.dart';
import 'package:lala/presentation/features/parent/taps/profile_view.dart';
import 'package:lala/presentation/widgets/home/custom_bottom_nav_bar.dart';

class ParentHomeView extends StatefulWidget {
  const ParentHomeView({super.key});

  @override
  State<ParentHomeView> createState() => _ParentHomeViewState();
}

class _ParentHomeViewState extends State<ParentHomeView> {
  int _currentIndex = 0;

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
  Widget build(BuildContext context) {
    final safeIndex = _currentIndex < _parentPages.length
        ? _currentIndex
        : _parentPages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: IndexedStack(index: safeIndex, children: _parentPages),
      bottomNavigationBar: CustomBottomNavBar(
        items: _parentNavItems,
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
