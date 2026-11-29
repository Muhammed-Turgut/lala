import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/presentation/view_models/parent_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class StudentDetailEditView extends StatefulWidget {
  const StudentDetailEditView({
    super.key,
    required this.student,
  });

  final StudentModel student;

  @override
  State<StudentDetailEditView> createState() => _StudentDetailEditViewState();
}

class _StudentDetailEditViewState extends State<StudentDetailEditView> {
  late TextEditingController _emergencyContactController;
  late TextEditingController _emergencyPhoneController;
  late TextEditingController _allergiesController;
  late TextEditingController _chronicDiseasesController;
  late TextEditingController _addressController;

  DateTime? _selectedBirthDate;
  String? _selectedBloodType;
  bool _isSaving = false;

  static const List<String> _bloodTypes = [
    'A Rh(+)',
    'A Rh(-)',
    'B Rh(+)',
    'B Rh(-)',
    '0 Rh(+)',
    '0 Rh(-)',
    'AB Rh(+)',
    'AB Rh(-)',
  ];

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _emergencyContactController =
        TextEditingController(text: s.emergencyContactName ?? '');
    _emergencyPhoneController =
        TextEditingController(text: s.emergencyPhone ?? '');
    _allergiesController = TextEditingController(text: s.allergies ?? '');
    _chronicDiseasesController =
        TextEditingController(text: s.chronicDiseases ?? '');
    _addressController = TextEditingController(text: s.address ?? '');

    _selectedBirthDate = s.birthDate;
    _selectedBloodType = s.bloodType;
  }

  @override
  void dispose() {
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    _allergiesController.dispose();
    _chronicDiseasesController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initialDate =
        _selectedBirthDate ?? DateTime(now.year - 8, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 20),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.secondaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  Future<void> _saveStudent() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    final updatedStudent = widget.student.copyWith(
      emergencyContactName: _emergencyContactController.text.trim(),
      emergencyPhone: _emergencyPhoneController.text.trim(),
      allergies: _allergiesController.text.trim(),
      chronicDiseases: _chronicDiseasesController.text.trim(),
      address: _addressController.text.trim(),
      bloodType: _selectedBloodType,
      birthDate: _selectedBirthDate,
    );

    final parentVm = context.read<ParentProfileViewModel>();
    final success = await parentVm.updateStudentDetails(updatedStudent);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      CommonMessageBar.showError(
        context,
        '${widget.student.firstName} adlı öğrencinin detay ve sağlık bilgileri güncellendi.',
      );
      if (context.canPop()) {
        context.pop();
      }
    } else {
      final errorMsg = parentVm.state.localizedErrorMessage;
      CommonMessageBar.showError(
        context,
        errorMsg ?? 'Güncelleme sırasında bir hata oluştu.',
      );
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Seçilmedi (Tıklayın)';
    return '${dt.day.toString().padLeft(2, '0')}.'
        '${dt.month.toString().padLeft(2, '0')}.'
        '${dt.year}';
  }

  int? _calculateAge(DateTime? birthDate) {
    if (birthDate == null) return null;
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age >= 0 ? age : null;
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    final calculatedAge = _calculateAge(_selectedBirthDate);

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Row inside ScrollView
              Row(
                children: [
                  CustomBackButton(
                    width: 34,
                    height: 34,
                    onTap: () {
                      if (context.canPop()) {
                        context.pop();
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Öğrenci Detay Bilgileri',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          'Acil durum, alerji ve kişisel bilgileri düzenleyin',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'Sora',
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Readonly Student Info Header Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.activeBorderColor,
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.activeBorderColor,
                            offset: Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.fullName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${student.className ?? "Sınıf Belirtilmedi"} · ${student.schoolName ?? "Okul Belirtilmedi"}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Sora',
                              color: Colors.black54,
                            ),
                          ),
                          if (student.studentNo != null &&
                              student.studentNo!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Öğrenci No: ${student.studentNo}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Sora',
                                color: AppColors.activeBorderColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Section 1: İkincil Acil Durum İletişim
                    _buildCategoryCard(
                      title: 'İkincil Acil Durum İletişim',
                      subtitle:
                          'Asıl veliye ulaşılamadığı durumlarda ulaşılacak yakın numarası',
                      children: [
                        CustomTextField(
                          controller: _emergencyContactController,
                          hintText: 'Örn: Zeynep Yılmaz (Annesi / Teyzesi)',
                          labelText: 'İkincil İletişim Kişisi & Yakınlık',
                          borderColor: AppColors.borderColor,
                          activeBorderColor: AppColors.secondaryColor,
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          controller: _emergencyPhoneController,
                          hintText: 'Örn: 0532 123 45 67',
                          labelText: 'İkincil Acil Durum Telefon Numarası',
                          keyboardType: TextInputType.phone,
                          borderColor: AppColors.borderColor,
                          activeBorderColor: AppColors.secondaryColor,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Section 2: Sağlık & Medikal Notlar
                    _buildCategoryCard(
                      title: 'Sağlık & Medikal Bilgiler',
                      subtitle:
                          'Alerjiler, kronik rahatsızlıklar ve kan grubu bilgisi',
                      children: [
                        CustomTextField(
                          controller: _allergiesController,
                          hintText:
                              'Örn: Yer fıstığı alerjisi, Penisilin alerjisi',
                          labelText: 'Alerjiler',
                          maxLines: 2,
                          borderColor: AppColors.borderColor,
                          activeBorderColor: AppColors.purpleBorderColor,
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          controller: _chronicDiseasesController,
                          hintText:
                              'Örn: Astım hastası, inhaler kullanıyor / Diyabet',
                          labelText: 'Kronik Rahatsızlıklar & İlaçlar',
                          maxLines: 2,
                          borderColor: AppColors.borderColor,
                          activeBorderColor: AppColors.purpleBorderColor,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Kan Grubu Seçiniz:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _bloodTypes.map((bType) {
                            final isSelected = _selectedBloodType == bType;
                            return ChoiceChip(
                              selected: isSelected,
                              showCheckmark: false,
                              backgroundColor: Colors.white,
                              selectedColor: AppColors.purpleColor,
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.purpleBorderColor
                                    : AppColors.borderColor,
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              label: Text(
                                bType,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  _selectedBloodType = selected ? bType : null;
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Section 3: Kişisel Bilgiler & Adres
                    _buildCategoryCard(
                      title: 'Kişisel Bilgiler & Ev Adresi',
                      subtitle:
                          'Doğum tarihi, hesaplanan yaş ve ikamet adresi',
                      children: [
                        GestureDetector(
                          onTap: _pickBirthDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.borderColor,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.cake_rounded,
                                  color: AppColors.secondaryColor,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Doğum Tarihi',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontFamily: 'Sora',
                                          color: Colors.black54,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        _formatDate(_selectedBirthDate),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontFamily: 'Sora',
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (calculatedAge != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondaryColor
                                          .withAlpha(25),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.secondaryColor,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      '$calculatedAge Yaşında',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: 'Sora',
                                        color: AppColors.secondaryColor,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          controller: _addressController,
                          hintText:
                              'Örn: Atatürk Mah. Lale Sok. No: 12 Kadıköy / İstanbul',
                          labelText: 'Ev Adresi',
                          maxLines: 3,
                          borderColor: AppColors.borderColor,
                          activeBorderColor: AppColors.secondaryColor,
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // Kaydet Button
                    CustomButton(
                      width: double.infinity,
                      minimumSize: const Size(0, 50),
                      borderRadius: 18,
                      borderColor: AppColors.activeBorderColor,
                      borderWidth: 2.5,
                      backgroundColor: AppColors.secondaryColor,
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.activeBorderColor,
                          offset: Offset(3, 3),
                          blurRadius: 0,
                        ),
                      ],
                      isLoading: _isSaving,
                      onPressButton: _saveStudent,
                      child: const Text(
                        'Öğrenci Bilgilerini Kaydet',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          );
  }

  Widget _buildCategoryCard({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.borderColor,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.borderColor,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              fontFamily: 'Sora',
              color: Colors.black87,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              fontFamily: 'Sora',
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
