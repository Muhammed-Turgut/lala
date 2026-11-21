import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lala/core/constants/app_colors.dart';

class BottomNavItem {
  const BottomNavItem({
    required this.label,
    required this.svgAsset,
    this.activeSvgAsset,
  });

  final String label;
  final String svgAsset;
  final String? activeSvgAsset;
}

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<BottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: DecoratedBox(
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topRight: Radius.circular(32), topLeft: Radius.circular(32)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isActive = index == currentIndex;

              return InkWell(
                onTap: () => onTap(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.secondaryColor : null,
                    border: isActive
                        ? Border.all(
                            color: AppColors.activeBorderColor,
                            width: 3,
                          )
                        : null,
                    borderRadius: isActive ? BorderRadius.circular(32) : null,
                    boxShadow: isActive
                        ? [
                            const BoxShadow(
                              color: AppColors.activeBorderColor,
                              offset: Offset(3,2),
                              blurRadius: 0,
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        isActive && item.activeSvgAsset != null
                            ? item.activeSvgAsset!
                            : item.svgAsset,
                        width: isActive ? 38 : 32,
                        height: isActive ? 38 : 32,
                        colorFilter: ColorFilter.mode(
                          isActive ? Colors.white : AppColors.borderColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(width: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'sora',
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
