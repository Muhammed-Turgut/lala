import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';

class CustomNotificationIcon extends StatelessWidget {
  final VoidCallback onTap;
  const CustomNotificationIcon({required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(100)),
        border: Border.all(color: AppColors.borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.borderColor,
            offset: Offset(2, 1),
            blurRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SvgPicture.asset(AppAssets.notificationIcon),
      ),
      )
    );
  }
}
