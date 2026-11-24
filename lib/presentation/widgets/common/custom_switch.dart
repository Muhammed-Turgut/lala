import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';

class CustomSwitch extends StatelessWidget {
  const CustomSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.activeBorderColor,
    this.inactiveColor,
    this.inactiveBorderColor,
    this.width = 52,
    this.height = 30,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? activeColor;
  final Color? activeBorderColor;
  final Color? inactiveColor;
  final Color? inactiveBorderColor;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    const shadowOffset = Offset(2, 2);
    final effectiveActiveBg = activeColor ?? AppColors.secondaryColor;
    final effectiveActiveBorder =
        activeBorderColor ?? AppColors.activeBorderColor;
    final effectiveInactiveBg = inactiveColor ?? Colors.white;
    final effectiveInactiveBorder =
        inactiveBorderColor ?? AppColors.borderColor;

    final currentBg = value ? effectiveActiveBg : effectiveInactiveBg;
    final currentBorder =
        value ? effectiveActiveBorder : effectiveInactiveBorder;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: width,
        height: height,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: currentBg,
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(
            color: currentBorder,
            width: value ? 2.5 : 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: currentBorder,
              offset: shadowOffset,
              blurRadius: 0,
            ),
          ],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: height - 10,
            height: height - 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? Colors.white : Colors.grey[400],
              border: Border.all(
                color: value ? effectiveActiveBorder : AppColors.borderColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
