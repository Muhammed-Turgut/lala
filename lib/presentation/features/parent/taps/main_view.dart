import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_notification_icon.dart';
import 'package:lala/presentation/widgets/home/schedule_section_widget.dart';

class ParentMainView extends StatefulWidget {
  const ParentMainView({super.key});

  @override
  State<ParentMainView> createState() => _ParentMainViewState();
}

class _ParentMainViewState extends State<ParentMainView> {
  static const _posts = [
    (
      title: 'Müze Gezisi',
      description:
          'Değerli velilerimiz, 26 Kasımda müze gezisi yapacağız. '
          'Katılmak isteyen öğrenciler buradan bildirebilir.',
      image: AppAssets.mockMuseumImage,
      buttonLabel: 'Katılım Bildir',
    ),
    (
      title: 'Veli Toplantısı',
      description:
          '27 Kasım Perşembe günü sınıfımızda veli toplantısı yapılacaktır. '
          'Katılımınızı bekliyoruz.',
      image: AppAssets.mockWeekMeetImage,
      buttonLabel: 'Detayları Gör',
    ),
    (
      title: 'Sınav Hatırlatması',
      description:
          'Önümüzdeki hafta yapılacak sınavların tarih ve konu bilgilerini '
          'buradan inceleyebilirsiniz.',
      image: AppAssets.mockExamImage,
      buttonLabel: 'Sınav Programı',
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
      final nextIndex = (_currentPostIndex + 1) % _posts.length;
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
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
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
    );
  }

  Widget _buildHeaderField() {
    return Container(
      width: double.infinity,
      height: 330,
      decoration: BoxDecoration(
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
                color: AppColors.activeBorderColor.withOpacity(0.3),
                borderRadius: BorderRadius.all(Radius.circular(100)),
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
                color: AppColors.activeBorderColor.withOpacity(0.3),
                borderRadius: BorderRadius.all(Radius.circular(100)),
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
                color: AppColors.activeBorderColor.withOpacity(0.3),
                borderRadius: BorderRadius.all(Radius.circular(100)),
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
                const SizedBox(height: 12),
                _buildTravelPosts(),
                const SizedBox(height: 8),
                _buildPostIndicators(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderMainBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(AppAssets.parentModeImage, width: 42),

            SizedBox(width: 8),

            Container(
              decoration: BoxDecoration(
                color: AppColors.inactiveBorder,
                borderRadius: BorderRadius.all(Radius.circular(8)),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white,
                    offset: Offset(2, 1),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: SvgPicture.asset(AppAssets.defaultUserIcon),
              ),
            ),

            SizedBox(width: 16),

            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selamlar, iyi günler",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                    height: 1,
                  ),
                ),

                Text(
                  "Zeynep",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),

        CustomNotificationIcon(
          onTap: () {
            // bilidirm paneline transfer için tıklama özelliği eklendi.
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
        itemCount: _posts.length,
        onPageChanged: (index) {
          setState(() {
            _currentPostIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final post = _posts[index];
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
      children: List.generate(_posts.length, (index) {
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
                borderRadius: BorderRadius.circular(isActive ? 12 : 12),
                boxShadow: [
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
                      const SizedBox(height: 20),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Text(
                          description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                            height: 1,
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
                        child: Text(
                          buttonLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontFamily: 'Sora',
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        onPressButton: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  imageAsset,
                  width: 120,
                  height: 120,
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
