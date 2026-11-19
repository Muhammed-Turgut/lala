import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/views/home/taps/class_view.dart';
import 'package:lala/presentation/views/home/taps/learn_view.dart';
import 'package:lala/presentation/views/home/taps/main_view.dart';
import 'package:lala/presentation/views/home/taps/message_view.dart';
import 'package:lala/presentation/views/home/taps/profile_view.dart';
import 'package:lala/presentation/widgets/home/custom_bottom_nav_bar.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key, this.pages, this.bottomNavItems});

  final List<Widget>? pages;
  final List<BottomNavItem>? bottomNavItems;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;

  static const _defaultItems = [
    BottomNavItem(label: 'Ana Sayfa', svgAsset: AppAssets.homeIcon),
    BottomNavItem(label: 'Öğrenme', svgAsset: AppAssets.learnIcon),
    BottomNavItem(label: 'Sınıf', svgAsset: AppAssets.classIcon),
    BottomNavItem(label: 'Mesajlar', svgAsset: AppAssets.messageIcon),
    BottomNavItem(label: 'Profil', svgAsset: AppAssets.profileIcon),
  ];

  @override
  Widget build(BuildContext context) {
    final items = widget.bottomNavItems ?? _defaultItems;
    final pages =
        widget.pages ??
        const [
          MainView(),
          LearnView(),
          ClassView(),
          MessageView(),
          ProfileView(),
        ];

    assert(
      items.length == pages.length,
      'bottomNavItems ve pages listeleri aynı uzunlukta olmalıdır.',
    );

    final safeIndex = _currentIndex < pages.length
        ? _currentIndex
        : pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: IndexedStack(index: safeIndex, children: pages),
      bottomNavigationBar: CustomBottomNavBar(
        items: items,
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
