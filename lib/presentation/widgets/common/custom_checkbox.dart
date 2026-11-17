import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';

class CustomCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final double size;
  final String icon;          // seçiliyken görünecek ikon
  final Color? activeColor;     // seçiliyken kutu dolgu rengi

  const CustomCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 28,
    this.icon = AppAssets.okIcon,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    const shadow = 3.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.only(right: shadow, bottom: shadow),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: value
                ? (activeColor ?? AppColors.scaffoldColor)
                : AppColors.scaffoldColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              width: 2,
              color: value
                  ? AppColors.activeBorderColor
                  : AppColors.borderColor,
            ),
            boxShadow: [
              BoxShadow(
                color: value ? AppColors.activeBorderColor : AppColors.borderColor,
                offset: const Offset(shadow, shadow), // sağ + alt
                blurRadius: 0,
              ),
            ],
          ),
          child: value
              ? Padding(
                padding: const EdgeInsets.all(2.0),
                child: SvgPicture.asset(icon),
              )
              : null,
        ),
      ),
    );
  }
}