import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_colors.dart';

typedef StudentSelectorItem = ({String name, String grade, String avatar});

class StudentSelectorWidget extends StatelessWidget {
  const StudentSelectorWidget({
    super.key,
    required this.students,
    required this.selectedIndex,
    required this.onStudentSelected,
    this.padding = EdgeInsets.zero,
    this.title,
  });

  final List<StudentSelectorItem> students;
  final int selectedIndex;
  final ValueChanged<int> onStudentSelected;
  final EdgeInsetsGeometry padding;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title!.isNotEmpty) ...[
          Padding(
            padding: padding is EdgeInsets ? padding : EdgeInsets.zero,
            child: Text(
              title!,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontFamily: 'Sora',
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        SizedBox(
          height: 58,
          child: ListView.builder(
            padding: padding,
            scrollDirection: Axis.horizontal,
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              final isSelected = index == selectedIndex;
              return GestureDetector(
                onTap: () => onStudentSelected(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 10, top: 2, bottom: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.secondaryColor
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.activeBorderColor
                          : AppColors.borderColor,
                      width: isSelected ? 3 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected
                            ? AppColors.activeBorderColor
                            : AppColors.borderColor,
                        offset: const Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: isSelected
                            ? Colors.white
                            : AppColors.secondaryColor.withValues(alpha: 0.1),
                        child: Text(
                          student.avatar,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? AppColors.secondaryColor
                                : Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: isSelected
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          Text(
                            student.grade,
                            style: TextStyle(
                              fontSize: 10,
                              color: isSelected
                                  ? Colors.white70
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
