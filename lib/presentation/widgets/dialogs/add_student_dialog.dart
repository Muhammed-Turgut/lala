import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class AddStudentDialog extends StatefulWidget {
  const AddStudentDialog({required this.classId, required this.className, super.key});

  final String classId;
  final String className;

  static Future<bool?> show(BuildContext context, {required String classId, required String className}) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AddStudentDialog(classId: classId, className: className),
    );
  }

  @override
  State<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<AddStudentDialog> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _studentNoController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _firstNameController.addListener(_onTextChanged);
    _lastNameController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _firstNameController.removeListener(_onTextChanged);
    _lastNameController.removeListener(_onTextChanged);
    _firstNameController.dispose();
    _lastNameController.dispose();
    _studentNoController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _firstNameController.text.trim().isNotEmpty &&
      _lastNameController.text.trim().isNotEmpty;

  Future<void> _submit() async {
    if (!_isValid || _isLoading) return;

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final studentNo = _studentNoController.text.trim();

    setState(() => _isLoading = true);

    final success = await context.read<ClassViewModel>().addStudentToClass(
          classId: widget.classId,
          firstName: firstName,
          lastName: lastName,
          studentNo: studentNo.isNotEmpty ? studentNo : null,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      CommonMessageBar.showError(
        context,
        '$firstName $lastName başarıyla sınıfa eklendi.',
      );
      Navigator.of(context).pop(true);
    } else {
      CommonMessageBar.showError(
        context,
        'Öğrenci eklenirken hata oluştu. Lütfen tekrar deneyin.',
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
                  Expanded(
                    child: Text(
                      '${widget.className} - Öğrenci Ekle',
                      style: const TextStyle(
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
              CustomTextField(
                controller: _firstNameController,
                labelText: 'Öğrenci Adı',
                hintText: 'Örn: Zeynep',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _lastNameController,
                labelText: 'Öğrenci Soyadı',
                hintText: 'Örn: Yılmaz',
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _studentNoController,
                labelText: 'Öğrenci Numarası (Opsiyonel)',
                hintText: 'Örn: 104',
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
                  'Öğrenciyi Kaydet',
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
