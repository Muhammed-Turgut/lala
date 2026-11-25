import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';

class CustomEditIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;

  const CustomEditIconButton({
    required this.onTap,
    this.size = 22,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(100)),
          border: Border.all(color: AppColors.secondaryColor, width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: AppColors.activeBorderColor,
              offset: Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SvgPicture.asset(
            AppAssets.editIcon,
            width: size,
            height: size,
            colorFilter: const ColorFilter.mode(
              AppColors.secondaryColor,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}
