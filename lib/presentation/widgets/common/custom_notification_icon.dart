import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/view_models/notification_view_model.dart';
import 'package:provider/provider.dart';

class CustomNotificationIcon extends StatelessWidget {
  const CustomNotificationIcon({
    required this.onTap,
    this.unreadCount,
    super.key,
  });

  final VoidCallback onTap;
  final int? unreadCount;

  @override
  Widget build(BuildContext context) {
    final notificationVm = Provider.of<NotificationViewModel?>(context);
    final count = unreadCount ?? notificationVm?.state.unreadCount ?? 0;
    final badgeLabel = count > 9 ? '9+' : '$count';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.all(Radius.circular(100)),
              border: Border.all(color: AppColors.borderColor, width: 3),
              boxShadow: const [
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
          ),
          if (count > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.purpleColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.purpleBorderColor,
                      offset: Offset(1.5, 1.5),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    badgeLabel,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
