import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/course_assignment_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class TeacherJoinClassDialog extends StatefulWidget {
  const TeacherJoinClassDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => const TeacherJoinClassDialog(),
    );
  }

  @override
  State<TeacherJoinClassDialog> createState() => _TeacherJoinClassDialogState();
}

class _TeacherJoinClassDialogState extends State<TeacherJoinClassDialog> {
  final _codeController = TextEditingController();
  bool _isLoading = false;

  ClassModel? _foundClass;
  List<CourseAssignmentModel> _classCourses = const [];
  CourseAssignmentModel? _selectedCourse;

  @override
  void initState() {
    super.initState();
    _codeController.addListener(_onCodeChanged);
  }

  void _onCodeChanged() => setState(() {});

  @override
  void dispose() {
    _codeController.removeListener(_onCodeChanged);
    _codeController.dispose();
    super.dispose();
  }

  bool get _hasCode => _codeController.text.trim().isNotEmpty;

  Future<void> _findClass() async {
    if (!_hasCode || _isLoading) return;
    setState(() => _isLoading = true);

    final cls = await context
        .read<ClassViewModel>()
        .getClassByInviteCode(_codeController.text.trim());
    if (!mounted) return;

    if (cls == null) {
      setState(() => _isLoading = false);
      CommonMessageBar.showError(
        context,
        'Bu davet koduna ait sınıf bulunamadı.',
      );
      return;
    }

    final courses = await context
        .read<CurriculumViewModel>()
        .fetchAssignmentsForClass(cls);
    if (!mounted) return;

    final teacherBranch = context
        .read<TeacherProfileViewModel>()
        .state
        .teacher
        ?.effectiveBranchKey;

    CourseAssignmentModel? preselected;
    if (teacherBranch != null && teacherBranch.isNotEmpty) {
      for (final c in courses) {
        if (c.courseKey == teacherBranch) {
          preselected = c;
          break;
        }
      }
    }
    preselected ??= courses.firstWhere(
      (c) => !c.hasTeacher,
      orElse: () => courses.first,
    );

    setState(() {
      _isLoading = false;
      _foundClass = cls;
      _classCourses = courses;
      _selectedCourse = preselected;
    });
  }

  Future<void> _submitRequest() async {
    final cls = _foundClass;
    final course = _selectedCourse;
    if (cls == null || course == null || _isLoading) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (cls.isClassTeacher(user.uid)) {
      CommonMessageBar.showError(
        context,
        'Zaten bu sınıfın sınıf öğretmenisiniz.',
      );
      return;
    }

    final teacher = context.read<TeacherProfileViewModel>().state.teacher;
    final teacherName = teacher?.fullName.isNotEmpty == true
        ? teacher!.fullName
        : (user.displayName ?? 'Branş Öğretmeni');

    setState(() => _isLoading = true);

    final ok = await context.read<CurriculumViewModel>().submitBranchJoinRequest(
          targetClass: cls,
          teacherUid: user.uid,
          teacherName: teacherName,
          courseKey: course.courseKey,
          courseDisplayName: course.displayName,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (ok) {
      CommonMessageBar.showError(
        context,
        '${cls.name} (${course.displayName}) için katılım başvurunuz sınıf öğretmenine iletildi.',
      );
      Navigator.of(context).pop(true);
    } else {
      CommonMessageBar.showError(
        context,
        'Başvuru gönderilirken bir hata oluştu.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.borderColor, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Branş Öğretmeni Olarak Katıl',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: SvgPicture.asset(
                        AppAssets.cancelIcon,
                        width: 26,
                        height: 26,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_foundClass == null) ...[
                const Text(
                  'Sınıf öğretmeninden aldığınız sınıf davet kodunu girin ve dersinizi listeden seçerek başvurun.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontFamily: 'Sora',
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _codeController,
                  labelText: 'Sınıf Davet Kodu',
                  hintText: 'Örn: 5A-4821',
                ),
                const SizedBox(height: 20),
                CustomButton(
                  borderRadius: 16,
                  borderColor: _hasCode
                      ? AppColors.activeBorderColor
                      : AppColors.borderColor,
                  borderWidth: 2,
                  backgroundColor: _hasCode
                      ? AppColors.secondaryColor
                      : AppColors.inactiveBorder,
                  isLoading: _isLoading,
                  onPressButton: _hasCode && !_isLoading ? _findClass : null,
                  child: Text(
                    'Sınıfı ve Dersleri Getir',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: _hasCode ? Colors.white : Colors.black54,
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.secondaryColor,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _foundClass!.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: AppColors.secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _foundClass!.grade,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Gireceğiniz Branş Dersini Seçin:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 230),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _classCourses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final c = _classCourses[index];
                      final isSelected =
                          _selectedCourse?.courseKey == c.courseKey;
                      final cColor = AppColors.getCourseColorByKey(c.colorKey);
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCourse = c),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? cColor.withAlpha(28)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? cColor : AppColors.borderColor,
                              width: isSelected ? 2.5 : 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  c.displayName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: isSelected ? cColor : Colors.black87,
                                  ),
                                ),
                              ),
                              Text(
                                c.hasTeacher
                                    ? 'Mevcut: ${c.teacherName}'
                                    : 'Boş Slot',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Sora',
                                  color: c.hasTeacher
                                      ? Colors.black54
                                      : AppColors.approveBorderColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                CustomButton(
                  borderRadius: 16,
                  borderColor: AppColors.activeBorderColor,
                  borderWidth: 2,
                  backgroundColor: AppColors.secondaryColor,
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.activeBorderColor,
                      offset: Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                  isLoading: _isLoading,
                  onPressButton: _isLoading ? null : _submitRequest,
                  child: const Text(
                    'Katılım Başvurusu Gönder',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
