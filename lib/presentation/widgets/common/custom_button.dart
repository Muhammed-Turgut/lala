import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final Widget
  child; // customText yerine daha genel isim (herhangi bir widget olabilir)
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? disabledBackgroundColor;
  final Color? disabledForegroundColor;
  final VoidCallback? onPressButton;

  final double? width;
  final double? height;
  final Size? minimumSize;
  final MaterialTapTargetSize? tapTargetSize;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final double elevation;
  final List<BoxShadow>? boxShadow;
  final Color? borderColor;
  final double borderWidth;
  final double vertical;
  final double horizontal;

  final bool isLoading;
  final Color? loadingColor;
  final double loadingSize;

  final Widget? icon; // sol tarafa ikon koymak istersen
  final MainAxisAlignment contentAlignment;

  const CustomButton({
    super.key,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
    required this.onPressButton,
    this.width,
    this.height,
    this.minimumSize,
    this.tapTargetSize,
    this.padding,
    this.borderRadius = 8,
    this.horizontal = 16,
    this.vertical = 12,
    this.elevation = 0,
    this.boxShadow,
    this.borderColor,
    this.borderWidth = 1,
    this.isLoading = false,
    this.loadingColor,
    this.loadingSize = 20,
    this.icon,
    this.contentAlignment = MainAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressButton;

    final buttonChild = isLoading
        ? SizedBox(
            width: loadingSize,
            height: loadingSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: loadingColor ?? foregroundColor ?? Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: contentAlignment,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 8)],
              Flexible(child: child),
            ],
          );

    final button = ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: minimumSize,
        tapTargetSize: tapTargetSize,
        disabledBackgroundColor:
            disabledBackgroundColor ?? backgroundColor?.withOpacity(0.5),
        disabledForegroundColor:
            disabledForegroundColor ?? foregroundColor?.withOpacity(0.5),
        elevation: elevation,
        padding:
            padding ??
            EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: borderColor != null
              ? BorderSide(color: borderColor!, width: borderWidth)
              : BorderSide.none,
        ),
      ),
      onPressed: effectiveOnPressed,
      child: buttonChild,
    );
    final buttonWithShadow = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: boxShadow,
      ),
      child: button,
    );

    // width ve/veya height verilmişse SizedBox ile sarmala
    if (width != null || height != null) {
      return SizedBox(width: width, height: height, child: buttonWithShadow);
    }

    return buttonWithShadow;
  }
}
