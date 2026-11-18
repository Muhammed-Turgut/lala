import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const CustomBackButton({required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.secondaryColor,
          border: Border.all(width: 3, color: AppColors.activeBorderColor),
          borderRadius: BorderRadius.circular(100),
          boxShadow: [
            BoxShadow(
              color:  AppColors.activeBorderColor,
              blurRadius: 0,
              offset: const Offset(4, 2),
            )
          ]
        ),
        child: Padding(
          padding: const EdgeInsets.all(2.0),
          child: SvgPicture.asset(
            AppAssets.arrowBackIcon,
            colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}
