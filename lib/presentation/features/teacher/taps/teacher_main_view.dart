import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_notification_icon.dart';
import 'package:lala/presentation/widgets/home/teacher_schedule_section_widget.dart';
import 'package:provider/provider.dart';

class TeacherMainView extends StatefulWidget {
  const TeacherMainView({super.key});

  @override
  State<TeacherMainView> createState() => _TeacherMainViewState();
}

class _TeacherMainViewState extends State<TeacherMainView> {
  static const _teacherPosts = [
    (
      title: 'Ders ve Yoklama Takibi',
      description:
          'Sınıflarınızın bugünkü ders programını ve öğrencilerin devam durumunu takip edebilirsiniz.',
      image: AppAssets.clockImage,
      buttonLabel: 'Ders Programı',
    ),
    (
      title: 'Sınıf Duyuruları ve Paylaşımlar',
      description:
          'Velilerinizle sınav sonuçlarını, etkinlikleri ve önemli tarihleri hızlıca paylaşabilirsiniz.',
      image: AppAssets.megaphoneImage,
      buttonLabel: 'Duyuru Oluştur',
    ),
  ];

  final PageController _postPageController = PageController();
  Timer? _postTimer;
  int _currentPostIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<TeacherProfileViewModel>().listenToProfile(user.uid);
      }
    });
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
              child: TeacherScheduleSectionWidget(),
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
                _buildHeaderMainBar(),
                const SizedBox(height: 4),
                _buildTravelPosts(),
                const SizedBox(height: 4),
                _buildPostIndicators(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderMainBar() {
    final profileVm = context.watch<TeacherProfileViewModel>();
    final user = FirebaseAuth.instance.currentUser;
    final teacher = profileVm.state.teacher;
    final name = profileVm.state.displayName.isNotEmpty
        ? profileVm.state.displayName
        : (user?.displayName ?? user?.email?.split('@').first ?? 'Öğretmenim');

    final photoUrl = (teacher?.photoUrl != null && teacher!.photoUrl!.trim().isNotEmpty)
        ? teacher.photoUrl!.trim()
        : user?.photoURL;
    final hasPhoto = photoUrl != null && photoUrl.trim().isNotEmpty;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(AppAssets.teacherModeImage, width: 42),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => context.push('/teacher_edit_profile'),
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamlar, Öğretmenim',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                        height: 1,
                        fontFamily: 'Sora',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Sora',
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

  Widget _buildTravelPosts() {
    return SizedBox(
      height: 158,
      child: PageView.builder(
        controller: _postPageController,
        clipBehavior: Clip.none,
        itemCount: _teacherPosts.length,
        onPageChanged: (index) {
          setState(() {
            _currentPostIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final post = _teacherPosts[index];
          return Padding(
            padding: const EdgeInsets.all(4),
            child: _buildTravelPost(
              title: post.title,
              description: post.description,
              imageAsset: post.image,
              buttonLabel: post.buttonLabel,
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_teacherPosts.length, (index) {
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
                color: Colors.white.withAlpha(isActive ? 255 : 150),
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
                      const SizedBox(height: 14),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          height: 1.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Sora',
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
                        onPressButton: () {},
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
                  width: 100,
                  height: 100,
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
            width: 80,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}
