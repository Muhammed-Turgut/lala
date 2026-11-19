import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lala/core/constants/app_colors.dart';

class CustomSocialMediaButton extends StatelessWidget {
  final VoidCallback onTap;
  final String icon;
  const CustomSocialMediaButton({required this.icon, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: (){
          onTap;
        },
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              width: 2.53,
              color: AppColors.activeBorderColor,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.activeBorderColor,
                offset: Offset(2, 2),
                blurRadius: 0.0,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SvgPicture.asset(icon),
          ),
        )
    );;
  }
}
