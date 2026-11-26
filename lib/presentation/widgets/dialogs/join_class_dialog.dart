import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class JoinClassDialog extends StatefulWidget {
  const JoinClassDialog({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => const JoinClassDialog(),
    );
  }

  @override
  State<JoinClassDialog> createState() => _JoinClassDialogState();
}

class _JoinClassDialogState extends State<JoinClassDialog> {
  final _codeController = TextEditingController();
  final _studentNoController = TextEditingController();
  bool _isLoading = false;

  ClassModel? _foundClass;
  List<StudentModel> _classStudents = [];
  StudentModel? _selectedStudent;

  @override
  void initState() {
    super.initState();
    _codeController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _codeController.removeListener(_onTextChanged);
    _codeController.dispose();
    _studentNoController.dispose();
    super.dispose();
  }

  bool get _isCodeValid => _codeController.text.trim().isNotEmpty;

  Future<void> _searchCode() async {
    if (!_isCodeValid || _isLoading) return;

    final code = _codeController.text.trim();
    setState(() => _isLoading = true);

    final classModel = await context.read<ClassViewModel>().getClassByInviteCode(code);

    if (!mounted) return;

    if (classModel == null) {
      setState(() => _isLoading = false);
      CommonMessageBar.showError(context, 'Geçersiz davet kodu! Lütfen tekrar kontrol edin.');
      return;
    }

    final students = await context.read<ClassViewModel>().getStudentsForClass(classModel.id);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _foundClass = classModel;
      _classStudents = students;
      if (students.isNotEmpty) {
        _selectedStudent = students.first;
      }
    });
  }

  Future<void> _completeJoin() async {
    if (_foundClass == null || _selectedStudent == null || _isLoading) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(context, 'Oturum açmış veli bulunamadı.');
      return;
    }

    if (_selectedStudent!.studentNo != null &&
        _selectedStudent!.studentNo!.trim().isNotEmpty) {
      final inputNo = _studentNoController.text.trim();
      final expectedNo = _selectedStudent!.studentNo!.trim();
      if (inputNo.toLowerCase() != expectedNo.toLowerCase()) {
        CommonMessageBar.showError(
          context,
          'Girdiğiniz okul numarası eşleşmiyor. Lütfen doğru öğrenciyi veya numarayı kontrol ediniz.',
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    final success = await context.read<ClassViewModel>().linkParentToStudent(
          parentUid: user.uid,
          classId: _foundClass!.id,
          studentUid: _selectedStudent!.uid,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      context.read<ClassViewModel>().selectClass(_foundClass!.id);
      await context
          .read<ParentProfileViewModel>()
          .refreshChildren(selectStudentUid: _selectedStudent!.uid);
      if (!mounted) return;
      CommonMessageBar.showError(
        context,
        '${_foundClass!.name} sınıfına ve ${_selectedStudent!.fullName} adlı öğrencinize bağlandınız!',
      );
      Navigator.of(context).pop(true);
    } else {
      final errorMessage =
          context.read<ClassViewModel>().state.localizedErrorMessage;
      CommonMessageBar.showError(
        context,
        errorMessage ??
            'Sınıfa katılırken bir hata oluştu. Lütfen tekrar deneyin.',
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
                      'Davet Kodu İle Katıl',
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
              const SizedBox(height: 16),

              if (_foundClass == null) ...[
                const Text(
                  'Öğretmeninizin size ilettiği davet kodunu girerek sınıfa erişim sağlayabilirsiniz.',
                  style: TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'Sora'),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _codeController,
                  labelText: 'Sınıf Davet Kodu',
                  hintText: 'Örn: CL-1234 veya LALA-4A',
                ),
                const SizedBox(height: 24),
                CustomButton(
                  borderRadius: 16,
                  borderColor: _isCodeValid ? AppColors.activeBorderColor : AppColors.borderColor,
                  borderWidth: 2,
                  backgroundColor: _isCodeValid ? AppColors.secondaryColor : Colors.grey[300],
                  boxShadow: [
                    BoxShadow(
                      color: _isCodeValid ? AppColors.activeBorderColor : Colors.grey[400]!,
                      offset: const Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                  isLoading: _isLoading,
                  onPressButton: _isCodeValid && !_isLoading ? _searchCode : null,
                  child: Text(
                    'Sınıfı Bul',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: _isCodeValid ? Colors.white : Colors.grey[600],
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: Column(
                    children: [
                      SvgPicture.asset(
                        AppAssets.classIcon,
                        width: 36,
                        height: 36,
                        colorFilter: const ColorFilter.mode(
                          AppColors.secondaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _foundClass!.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                        ),
                      ),
                      Text(
                        '${_foundClass!.grade} · ${_foundClass!.studentCount} Öğrenci',
                        style: const TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Sora'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Lütfen bu sınıftaki çocuğunuzu seçin:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, fontFamily: 'Sora'),
                ),
                const SizedBox(height: 10),

                if (_classStudents.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Bu sınıfta henüz kayıtlı öğrenci yok. Öğretmeninizin önce öğrenci eklemesi gerekmektedir.',
                      style: TextStyle(fontSize: 12, color: Colors.grey, fontFamily: 'Sora'),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderColor, width: 2),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<StudentModel>(
                        value: _selectedStudent,
                        isExpanded: true,
                        items: _classStudents.map((student) {
                          return DropdownMenuItem<StudentModel>(
                            value: student,
                            child: Text(
                              student.fullName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Sora',
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedStudent = val;
                              _studentNoController.clear();
                            });
                          }
                        },
                      ),
                    ),
                  ),

                if (_selectedStudent != null &&
                    _selectedStudent!.studentNo != null &&
                    _selectedStudent!.studentNo!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _studentNoController,
                    labelText: 'Okul Numarası (Güvenlik Doğrulaması)',
                    hintText: 'Örn: 104',
                  ),
                ],
                const SizedBox(height: 24),
                CustomButton(
                  borderRadius: 16,
                  borderColor: (_selectedStudent != null && !_isLoading) ? AppColors.activeBorderColor : AppColors.borderColor,
                  borderWidth: 2,
                  backgroundColor: (_selectedStudent != null && !_isLoading) ? AppColors.secondaryColor : Colors.grey[300],
                  boxShadow: [
                    BoxShadow(
                      color: (_selectedStudent != null && !_isLoading) ? AppColors.activeBorderColor : Colors.grey[400]!,
                      offset: const Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                  isLoading: _isLoading,
                  onPressButton: (_selectedStudent != null && !_isLoading) ? _completeJoin : null,
                  child: Text(
                    'Sınıfa Bağlan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: (_selectedStudent != null && !_isLoading) ? Colors.white : Colors.grey[600],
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
