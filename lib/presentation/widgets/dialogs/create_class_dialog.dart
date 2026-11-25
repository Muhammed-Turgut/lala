import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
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
  final _nameController = TextEditingController();
  final _gradeController = TextEditingController();
  final _schoolController = TextEditingController();
  bool _isLoading = false;
  ClassModel? _createdClass;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onTextChanged);
    _gradeController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_onTextChanged);
    _gradeController.removeListener(_onTextChanged);
    _nameController.dispose();
    _gradeController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _nameController.text.trim().isNotEmpty &&
      _gradeController.text.trim().isNotEmpty;

  Future<void> _submit() async {
    if (!_isValid || _isLoading) return;

    final name = _nameController.text.trim();
    final grade = _gradeController.text.trim();
    final school = _schoolController.text.trim();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(context, 'Oturum açmış kullanıcı bulunamadı.');
      return;
    }

    setState(() => _isLoading = true);

    final newClass = await context.read<ClassViewModel>().createClass(
          name: name,
          grade: grade,
          teacherUid: user.uid,
          schoolName: school.isNotEmpty ? school : null,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (newClass != null) {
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
        backgroundColor: AppColors.scaffoldColor,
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
              const SizedBox(height: 12),
              const Text(
                'Velilerin sınıfa ve ders programına erişmesi için bu davet kodunu paylaşabilirsiniz:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontFamily: 'Sora',
                ),
              ),
              const SizedBox(height: 16),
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
      backgroundColor: AppColors.scaffoldColor,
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
              const Text(
                'Yeni Sınıf Oluştur',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 18),
              CustomTextField(
                controller: _nameController,
                labelText: 'Sınıf Adı',
                hintText: 'Örn: 4-A Sınıfı',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _gradeController,
                labelText: 'Şube / Kademe / Branş',
                hintText: 'Örn: Sınıf Öğretmenliği veya 4. Sınıf',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _schoolController,
                labelText: 'Okul Adı (Opsiyonel)',
                hintText: 'Örn: Cumhuriyet İlkokulu',
              ),
              const SizedBox(height: 24),
              CustomButton(
                borderRadius: 16,
                borderColor: _isValid ? AppColors.activeBorderColor : AppColors.borderColor,
                borderWidth: 2,
                backgroundColor: _isValid ? AppColors.secondaryColor : Colors.grey[300],
                boxShadow: [
                  BoxShadow(
                    color: _isValid ? AppColors.activeBorderColor : Colors.grey[400]!,
                    offset: const Offset(3, 3),
                    blurRadius: 0,
                  ),
                ],
                isLoading: _isLoading,
                onPressButton: _isValid && !_isLoading ? _submit : null,
                child: Text(
                  'Sınıfı Oluştur',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: _isValid ? Colors.white : Colors.grey[600],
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
