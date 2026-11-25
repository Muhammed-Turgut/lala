import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/schedule_item_model.dart';

class TeacherScheduleCardWidget extends StatelessWidget {
  const TeacherScheduleCardWidget({
    super.key,
    required this.item,
    this.onTap,
  });

  final ScheduleItemModel item;
  final VoidCallback? onTap;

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
      subtitleColor = Colors.white.withAlpha(230);
      badgeColor = Colors.white.withAlpha(64);
      badgeTextColor = Colors.white;
      statusText = 'Devam Ediyor';
      statusIcon = Icons.play_circle_fill_rounded;
    } else if (isCompleted) {
      cardBgColor = AppColors.approveColor;
      cardBorderColor = AppColors.approveBorderColor;
      textColor = Colors.white;
      subtitleColor = Colors.white.withAlpha(230);
      badgeColor = Colors.white.withAlpha(64);
      badgeTextColor = Colors.white;
      statusText = 'Tamamlandı';
      statusIcon = Icons.check_circle_rounded;
    }

    final classDisplayName = item.className ?? item.classId ?? 'Ders';

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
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
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cardBgColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: cardBorderColor,
                    width: isActive ? 3 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: cardBorderColor,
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
                            '$classDisplayName · ${item.courseName}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: textColor,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 12, color: badgeTextColor),
                              const SizedBox(width: 4),
                              Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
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
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Sora',
                        color: subtitleColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.meeting_room_outlined,
                          size: 14,
                          color: subtitleColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.classroom,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Sora',
                            color: subtitleColor,
                          ),
                        ),
                        if (item.studentCount != null) ...[
                          const SizedBox(width: 12),
                          Icon(
                            Icons.people_outline,
                            size: 14,
                            color: subtitleColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${item.studentCount} Öğrenci',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Sora',
                              color: subtitleColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
