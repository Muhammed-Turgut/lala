import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:provider/provider.dart';

class TeacherHomeworkAnalyticsView extends StatefulWidget {
  const TeacherHomeworkAnalyticsView({required this.homework, super.key});

  final ClassHomeworkModel homework;

  @override
  State<TeacherHomeworkAnalyticsView> createState() =>
      _TeacherHomeworkAnalyticsViewState();
}

class _TeacherHomeworkAnalyticsViewState
    extends State<TeacherHomeworkAnalyticsView> {
  @override
  Widget build(BuildContext context) {
    final classVm = context.watch<ClassViewModel>();
    final students = classVm.state.students;
    final liveHomework = classVm.state.homeworks.firstWhere(
      (hw) => hw.id == widget.homework.id,
      orElse: () => widget.homework,
    );

    final completedCount = students
        .where((s) => liveHomework.isCompletedFor(s.uid))
        .length;
    final completionRatio = students.isEmpty
        ? 0.0
        : (completedCount / students.length).clamp(0.0, 1.0);
    final completionPercent = (completionRatio * 100).round();

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar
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
                  const Text(
                    'Ödev Analizi & Takip',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ödev Özet Kartı
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.secondaryColor,
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.secondaryColor,
                            offset: Offset(3, 3),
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
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.getCourseColor(
                                    widget.homework.courseName,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  widget.homework.courseName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              if (widget.homework.aiEvaluationEnabled)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.purpleColor.withAlpha(30),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.purpleColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 14,
                                        color: AppColors.purpleColor,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'AI Kontrollü',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          fontFamily: 'Sora',
                                          color: AppColors.purpleColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.homework.description,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          if (widget.homework.pageRange != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Sayfa Aralığı: ${widget.homework.pageRange}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Sora',
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_filled_rounded,
                                size: 16,
                                color: AppColors.secondaryColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Son Teslim: ${widget.homework.dueDate}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Sora',
                                  color: AppColors.secondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // İstatistik Özet Kartı
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.approveBorderColor,
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.approveBorderColor,
                            offset: Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Teslimat Oranı',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                '$completedCount / ${students.length} Öğrenci (%$completionPercent)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: AppColors.approveColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: completionRatio,
                              minHeight: 12,
                              backgroundColor: AppColors.inactiveBorder,
                              color: AppColors.approveColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Öğrenci Teslimat Listesi
                    const Text(
                      'Sınıf Öğrencileri Teslimat Listesi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (students.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.borderColor,
                            width: 2,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Sınıfta henüz öğrenci bulunmuyor.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                              fontFamily: 'Sora',
                            ),
                          ),
                        ),
                      )
                    else
                      ...students.asMap().entries.map((entry) {
                        final student = entry.value;
                        final isDone = liveHomework.isCompletedFor(student.uid);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDone
                                  ? AppColors.approveBorderColor
                                  : AppColors.turkishBorderColor,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isDone
                                    ? AppColors.approveBorderColor
                                    : AppColors.turkishBorderColor,
                                offset: const Offset(2, 2),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: isDone
                                    ? AppColors.approveColor.withAlpha(30)
                                    : AppColors.turkishColor.withAlpha(30),
                                child: Text(
                                  student.firstName.isNotEmpty
                                      ? student.firstName[0].toUpperCase()
                                      : 'Ö',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Sora',
                                    color: isDone
                                        ? AppColors.approveColor
                                        : AppColors.turkishColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.fullName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: 'Sora',
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isDone
                                          ? 'Veli / Öğrenci Tarafından Tamamlandı'
                                          : 'Henüz teslim edilmedi',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontFamily: 'Sora',
                                        color: isDone
                                            ? AppColors.approveBorderColor
                                            : Colors.grey[600],
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? AppColors.approveColor
                                      : AppColors.turkishColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  isDone ? 'Tamam' : 'Eksik',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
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
