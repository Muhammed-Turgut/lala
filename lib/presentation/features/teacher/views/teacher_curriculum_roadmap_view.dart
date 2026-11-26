import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/curriculum/teacher_curriculum_section_widget.dart';
import 'package:provider/provider.dart';

class TeacherCurriculumRoadmapView extends StatelessWidget {
  const TeacherCurriculumRoadmapView({super.key});

  @override
  Widget build(BuildContext context) {
    final classVm = context.watch<ClassViewModel>();
    final classes = classVm.state.classes;
    final selectedClassId = classVm.state.selectedClassId;

    final selectedClass = classes.cast<ClassModel?>().firstWhere(
          (c) => c?.id == selectedClassId,
          orElse: () => classes.isNotEmpty ? classes.first : null,
        );

    final className = selectedClass?.name ?? 'Sınıfım';

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Column(
          children: [
            // Üst Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                children: [
                  CustomBackButton(
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '$className - Müfredat Yol Haritası',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: selectedClass == null
                    ? Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.borderColor,
                            width: 2,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Lütfen önce bir sınıf seçiniz.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Sora',
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      )
                    : TeacherCurriculumSectionWidget(
                        selectedClass: selectedClass,
                        isFullPage: true,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
