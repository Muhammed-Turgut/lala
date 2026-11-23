import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_notification_icon.dart';
import 'package:lala/presentation/widgets/home/schedule_section_widget.dart';

class TeacherMainView extends StatefulWidget {
  const TeacherMainView({super.key});

  @override
  State<TeacherMainView> createState() => _TeacherMainViewState();
}

class _TeacherMainViewState extends State<TeacherMainView> {
  static const _teacherPosts = [
    (
      title: 'Ders Yoklaması',
      description: '4-A Matematik dersi için yoklama alma zamanı geldi.',
      image: AppAssets.mockExamImage,
      buttonLabel: 'Yoklama Al',
    ),
    (
      title: 'Ödev Paylaşımı',
      description: 'Kesirler konusu alıştırmalarını sınıfa duyurun.',
      image: AppAssets.mockWeekMeetImage,
      buttonLabel: 'Ödev Ekle',
    ),
  ];

  final PageController _postPageController = PageController();
  Timer? _postTimer;
  int _currentPostIndex = 0;

  @override
  void initState() {
    super.initState();
    _postTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_postPageController.hasClients) return;
      final nextIndex = (_currentPostIndex + 1) % _teacherPosts.length;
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderField(),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: ScheduleSectionWidget(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderField() {
    return Container(
      width: double.infinity,
      height: 330,
      decoration: const BoxDecoration(
        color: AppColors.secondaryColor,
        border: Border(
          bottom: BorderSide(color: AppColors.activeBorderColor, width: 2),
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 50, left: 16, right: 16, bottom: 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      AppAssets.lalaText,
                      height: 26,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(50),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'ÖĞRETMEN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Sora',
                        ),
                      ),
                    ),
                  ],
                ),
                CustomNotificationIcon(onTap: () {}),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: PageView.builder(
                controller: _postPageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPostIndex = index;
                  });
                },
                itemCount: _teacherPosts.length,
                itemBuilder: (context, index) {
                  final post = _teacherPosts[index];
                  return _buildPostCard(post);
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _teacherPosts.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentPostIndex == index ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: _currentPostIndex == index
                        ? Colors.white
                        : Colors.white.withAlpha(100),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard((
    {String title, String description, String image, String buttonLabel}
  ) post) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor, width: 2),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  post.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Sora',
                  ),
                ),
                Text(
                  post.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    fontFamily: 'Sora',
                  ),
                ),
                CustomButton(
                  onPressButton: () {},
                  height: 36,
                  child: Text(
                    post.buttonLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontFamily: 'Sora',
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              post.image,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
