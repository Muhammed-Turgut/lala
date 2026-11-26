import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/constants/meb_curriculum_data.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/curriculum_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class CreateClassDialog extends StatefulWidget {
  const CreateClassDialog({super.key});

  static Future<ClassModel?> show(BuildContext context) {
    return showDialog<ClassModel>(
      context: context,
      builder: (context) => const CreateClassDialog(),
    );
  }

  @override
  State<CreateClassDialog> createState() => _CreateClassDialogState();
}

class _CreateClassDialogState extends State<CreateClassDialog> {
  final _schoolController = TextEditingController();
  int _selectedGradeLevel = 4;
  String _selectedBranchLetter = 'A';
  bool _isLoading = false;
  ClassModel? _createdClass;

  static const List<int> _grades = [1, 2, 3, 4, 5, 6, 7, 8];
  static const List<String> _branches = ['A', 'B', 'C', 'D', 'E', 'F'];

  List<String> get _defaultCourses {
    return MebCurriculumData.coursesForGrade(_selectedGradeLevel)
        .map((c) => c.displayName)
        .toList();
  }

  String get _assembledName => '$_selectedGradeLevel-$_selectedBranchLetter Sınıfı';
  String get _gradeDescription =>
      _selectedGradeLevel <= 4 ? 'İlkokul (Sınıf Öğretmenliği)' : 'Ortaokul (Branş Öğretmenliği)';

  @override
  void dispose() {
    _schoolController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(context, 'Oturum açmış kullanıcı bulunamadı.');
      return;
    }

    setState(() => _isLoading = true);

    final school = _schoolController.text.trim();

    final newClass = await context.read<ClassViewModel>().createClass(
          name: _assembledName,
          grade: _gradeDescription,
          teacherUid: user.uid,
          gradeLevel: _selectedGradeLevel,
          branchLetter: _selectedBranchLetter,
          courses: _defaultCourses,
          schoolName: school.isNotEmpty ? school : null,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (newClass != null) {
      final teacher = context.read<TeacherProfileViewModel>().state.teacher;
      final teacherName = teacher?.fullName.isNotEmpty == true
          ? teacher!.fullName
          : (user.displayName ?? 'Sınıf Öğretmeni');
      await context.read<CurriculumViewModel>().bindToClass(
            newClass,
            currentTeacherUid: user.uid,
            currentTeacherName: teacherName,
            currentTeacherBranchKey: teacher?.effectiveBranchKey,
          );
      if (!mounted) return;
      setState(() {
        _createdClass = newClass;
      });
    } else {
      CommonMessageBar.showError(
        context,
        'Sınıf oluşturulurken hata oluştu. Lütfen tekrar deneyin.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_createdClass != null) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderColor, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondaryColor.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.secondaryColor,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${_createdClass!.name} Başarıyla Oluşturuldu!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _createdClass!.grade,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Sora',
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Velilerin sınıfa bağlanması için bu davet kodunu paylaşabilirsiniz:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontFamily: 'Sora',
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.activeBorderColor, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.activeBorderColor,
                      offset: Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _createdClass!.inviteCode ?? 'KOD-YOK',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Sora',
                        letterSpacing: 2,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, color: AppColors.secondaryColor),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _createdClass!.inviteCode ?? ''));
                        CommonMessageBar.showError(context, 'Davet kodu kopyalandı!');
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                borderRadius: 16,
                borderColor: AppColors.activeBorderColor,
                borderWidth: 2,
                backgroundColor: AppColors.secondaryColor,
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.activeBorderColor,
                    offset: Offset(3, 3),
                    blurRadius: 0,
                  ),
                ],
                onPressButton: () => Navigator.of(context).pop(_createdClass),
                child: const Text(
                  'Tamam',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.borderColor, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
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
                      'Yeni Sınıf Oluştur',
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
              const SizedBox(height: 18),

              // Sınıf Seviyesi (1 - 8)
              const Text(
                'Sınıf Kademesi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _grades.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final grade = _grades[index];
                    final isSelected = _selectedGradeLevel == grade;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedGradeLevel = grade),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.secondaryColor : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.secondaryColor : AppColors.borderColor,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          '$grade. Sınıf',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // Şube Harfi Seçimi (A - F)
              const Text(
                'Şube Harfi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _branches.map((branch) {
                  final isSelected = _selectedBranchLetter == branch;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedBranchLetter = branch),
                    child: Container(
                      width: 40,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.secondaryColor : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? AppColors.secondaryColor : AppColors.borderColor,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          branch,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // İsim ve Kademe Önizleme Kutusu
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.secondaryColor, width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      _assembledName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Sora',
                        color: AppColors.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _gradeDescription,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Sora',
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              CustomTextField(
                controller: _schoolController,
                labelText: 'Okul Adı (Opsiyonel)',
                hintText: 'Örn: Atatürk İlkokulu',
              ),
              const SizedBox(height: 20),

              CustomButton(
                borderRadius: 16,
                borderColor: AppColors.activeBorderColor,
                borderWidth: 2,
                backgroundColor: AppColors.secondaryColor,
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.activeBorderColor,
                    offset: Offset(3, 3),
                    blurRadius: 0,
                  ),
                ],
                isLoading: _isLoading,
                onPressButton: _isLoading ? null : _submit,
                child: const Text(
                  'Sınıfı Oluştur',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
