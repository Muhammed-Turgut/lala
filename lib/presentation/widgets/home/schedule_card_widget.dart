import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/schedule_item_model.dart';

class ScheduleCardWidget extends StatelessWidget {
  const ScheduleCardWidget({
    super.key,
    required this.item,
  });

  final ScheduleItemModel item;

  @override
  Widget build(BuildContext context) {
    final courseColor = AppColors.getCourseColor(item.courseName);
    final courseBorderColor = AppColors.getCourseBorderColor(item.courseName);
    final isActive = item.status == ScheduleStatus.active;
    final isCompleted = item.status == ScheduleStatus.completed;

    Color cardBgColor = Colors.white;
    Color cardBorderColor = courseBorderColor;
    Color textColor = Colors.black87;
    Color subtitleColor = Colors.grey[700]!;
    Color badgeColor = Colors.grey[200]!;
    Color badgeTextColor = Colors.black87;
    String statusText = 'Sıradaki';
    IconData statusIcon = Icons.access_time_rounded;

    if (isActive) {
      cardBgColor = courseColor;
      cardBorderColor = courseBorderColor;
      textColor = Colors.white;
      subtitleColor = Colors.white.withValues(alpha: 0.9);
      badgeColor = Colors.white.withValues(alpha: 0.25);
      badgeTextColor = Colors.white;
      statusText = 'Devam Ediyor';
      statusIcon = Icons.play_circle_fill_rounded;
    } else if (isCompleted) {
      cardBgColor = Colors.grey[100]!;
      cardBorderColor = AppColors.borderColor;
      textColor = Colors.grey[800]!;
      subtitleColor = Colors.grey[600]!;
      badgeColor = Colors.green.withValues(alpha: 0.15);
      badgeTextColor = Colors.green[800]!;
      statusText = 'Tamamlandı';
      statusIcon = Icons.check_circle_rounded;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Sol Taraf: Saat Alanı
          SizedBox(
            width: 70,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.startTime,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: isActive ? courseColor : Colors.black87,
                  ),
                ),
                Text(
                  item.endTime,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Orta: İlerleme Çizgisi ve Noktası
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? courseColor
                      : isCompleted
                          ? Colors.green
                          : Colors.grey[400],
                  border: Border.all(
                    color: isActive ? courseBorderColor : Colors.white,
                    width: 2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Sağ Taraf: Ders Kartı
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardBgColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isActive
                      ? courseBorderColor
                      : isCompleted
                          ? AppColors.borderColor
                          : courseBorderColor,
                  width: isActive ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isActive
                        ? courseBorderColor
                        : AppColors.borderColor,
                    offset: const Offset(2, 2),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.courseName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 13, color: badgeTextColor),
                            const SizedBox(width: 4),
                            Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Sora',
                                color: badgeTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.topicTitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: subtitleColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: subtitleColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.teacherName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: subtitleColor,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.meeting_room_outlined,
                        size: 14,
                        color: subtitleColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.classroom,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
