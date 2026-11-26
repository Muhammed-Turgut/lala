import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/course_assignment_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';

class CurriculumUnitHeaderWidget extends StatelessWidget {
  const CurriculumUnitHeaderWidget({
    super.key,
    required this.assignment,
    required this.activeNode,
    required this.progressPercent,
    required this.isAllCompleted,
    this.totalUnitCount = 0,
    this.lastUpdatedByName,
  });

  final CourseAssignmentModel? assignment;
  final CurriculumNodeItem? activeNode;
  final double progressPercent;
  final bool isAllCompleted;
  final int totalUnitCount;
  final String? lastUpdatedByName;

  @override
  Widget build(BuildContext context) {
    final courseName = assignment?.displayName ?? 'Ders';
    final colorKey = assignment?.colorKey ?? courseName;
    final bgColor = isAllCompleted
        ? AppColors.approveColor
        : AppColors.getCourseColorByKey(colorKey);
    final borderColor = isAllCompleted
        ? AppColors.approveBorderColor
        : AppColors.getCourseBorderColorByKey(colorKey);

    final String sectionLabel;
    final String unitTitle;
    if (totalUnitCount == 0) {
      sectionLabel = '${courseName.toUpperCase()} MÜFREDATI';
      unitTitle = 'Henüz konu eklenmedi';
    } else if (isAllCompleted) {
      sectionLabel = 'TEBRİKLER · %100 TAMAMLANDI';
      unitTitle = '$courseName Müfredatı Tamamlandı!';
    } else if (activeNode != null) {
      sectionLabel = activeNode!.unit.isChestUnit
          ? '${courseName.toUpperCase()} · KONTROL NOKTASI'
          : '${courseName.toUpperCase()} · ${activeNode!.displayNumber}. ÜNİTE';
      unitTitle = activeNode!.unit.title;
    } else {
      sectionLabel = '${courseName.toUpperCase()} MÜFREDATI';
      unitTitle = courseName;
    }

    final teacherText = assignment?.hasTeacher == true
        ? 'Öğretmen: ${assignment!.teacherName}'
        : 'Öğretmen bekleniyor';

    final courseImage = AppAssets.getCourseImage(courseName);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        sectionLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white70,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(45),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '%${(progressPercent * 100).round()}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  unitTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lastUpdatedByName != null && lastUpdatedByName!.isNotEmpty
                      ? '$teacherText · Son düzenleyen: $lastUpdatedByName'
                      : teacherText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 68,
            height: 68,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(38),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withAlpha(90),
                width: 2,
              ),
            ),
            child: Image.asset(
              courseImage,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
