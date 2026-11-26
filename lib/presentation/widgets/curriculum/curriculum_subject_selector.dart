import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/course_assignment_model.dart';

class CurriculumSubjectSelector extends StatelessWidget {
  const CurriculumSubjectSelector({
    super.key,
    required this.assignments,
    required this.selectedCourseKey,
    required this.onCourseSelected,
    this.padding = EdgeInsets.zero,
  });

  final List<CourseAssignmentModel> assignments;
  final String? selectedCourseKey;
  final ValueChanged<CourseAssignmentModel> onCourseSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (assignments.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: padding,
      child: SizedBox(
        height: 62,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: assignments.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final item = assignments[index];
            final isSelected = item.courseKey == selectedCourseKey;
            final mainColor = AppColors.getCourseColorByKey(item.colorKey);
            final borderColor =
                AppColors.getCourseBorderColorByKey(item.colorKey);

            final teacherLabel = item.hasTeacher
                ? item.teacherName!
                : 'Öğretmen bekleniyor';

            return GestureDetector(
              onTap: () => onCourseSelected(item),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? mainColor : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? borderColor : AppColors.borderColor,
                    width: isSelected ? 3 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isSelected ? borderColor : AppColors.borderColor,
                      offset: const Offset(2, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.displayName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                        if (item.isCustom) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withAlpha(50)
                                  : mainColor.withAlpha(28),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'ÖZEL',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Sora',
                                color: isSelected ? Colors.white : mainColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      teacherLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Sora',
                        color: isSelected
                            ? Colors.white.withAlpha(225)
                            : (item.hasTeacher
                                ? Colors.black54
                                : AppColors.activeBorderColor),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
