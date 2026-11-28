import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback onTap;
  final double? width;
  final double? height;

  const CustomBackButton({
    required this.onTap,
    this.width,
    this.height,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.secondaryColor,
          border: Border.all(width: 2.5, color: AppColors.activeBorderColor),
          borderRadius: BorderRadius.circular(100),
          boxShadow: const [
            BoxShadow(
              color: AppColors.activeBorderColor,
              blurRadius: 0,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: SvgPicture.asset(
            AppAssets.arrowBackIcon,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}
