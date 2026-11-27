import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/constants/meb_curriculum_data.dart';
import 'package:lala/core/models/course_catalog_entry.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class TeacherEditProfileView extends StatefulWidget {
  const TeacherEditProfileView({super.key});

  @override
  State<TeacherEditProfileView> createState() => _TeacherEditProfileViewState();
}

class _TeacherEditProfileViewState extends State<TeacherEditProfileView> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _subjectController;
  late final TextEditingController _schoolController;
  late final TextEditingController _phoneController;
  late final TextEditingController _consultationDaysController;
  late final TextEditingController _consultationHoursController;

  File? _pickedImageFile;
  String _currentPhotoUrl = '';
  String _selectedBranchKey = 'sinif_ogretmenligi';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final teacherVm = context.read<TeacherProfileViewModel>();
    final teacher = teacherVm.state.teacher;
    final user = FirebaseAuth.instance.currentUser;

    _currentPhotoUrl = teacher?.photoUrl ?? user?.photoURL ?? '';

    _firstNameController = TextEditingController(
      text: teacher?.firstName ?? user?.displayName?.split(' ').first ?? '',
    );
    _lastNameController = TextEditingController(
      text: teacher?.lastName ??
          (user?.displayName != null && user!.displayName!.split(' ').length > 1
              ? user.displayName!.split(' ').sublist(1).join(' ')
              : ''),
    );
    final initialKey = teacher?.effectiveBranchKey ?? '';
    final matchedBranch = MebCurriculumData.teacherBranches.any(
      (b) => b.key == initialKey,
    )
        ? initialKey
        : CourseCatalogEntry.normalizeKey(
            teacher?.subject ?? teacher?.title ?? 'Sınıf Öğretmenliği',
          );
    _selectedBranchKey = MebCurriculumData.teacherBranches.any(
      (b) => b.key == matchedBranch,
    )
        ? matchedBranch
        : 'sinif_ogretmenligi';
    _subjectController = TextEditingController(
      text: MebCurriculumData.branchLabelForKey(_selectedBranchKey),
    );
    _schoolController = TextEditingController(
      text: teacher?.schoolName ?? 'Atatürk İlkokulu',
    );
    _phoneController = TextEditingController(
      text: teacher?.phoneNumber ?? '',
    );
    _consultationDaysController = TextEditingController(
      text: teacher?.consultationDays ?? 'Salı & Perşembe',
    );
    _consultationHoursController = TextEditingController(
      text: teacher?.consultationHours ?? '14:30 - 15:30',
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _subjectController.dispose();
    _schoolController.dispose();
    _phoneController.dispose();
    _consultationDaysController.dispose();
    _consultationHoursController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        await Permission.camera.request();
      } else {
        await Permission.photos.request();
      }

      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image != null) {
        setState(() {
          _pickedImageFile = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        CommonMessageBar.showError(
          context,
          'Fotoğraf seçilirken bir sorun oluştu.',
        );
      }
    }
  }

  void _showImageSourceBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => Container(
        decoration: const BoxDecoration(
          color: AppColors.scaffoldColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Profil Fotoğrafı Yükle',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  borderRadius: 16,
                  borderColor: AppColors.secondaryColor,
                  borderWidth: 2,
                  backgroundColor: AppColors.secondaryColor,
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.activeBorderColor,
                      offset: Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                  vertical: 10,
                  onPressButton: () {
                    Navigator.of(bottomSheetContext).pop();
                    _pickImage(ImageSource.camera);
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Kamera İle Çek',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                CustomButton(
                  borderRadius: 16,
                  borderColor: AppColors.purpleBorderColor,
                  borderWidth: 2,
                  backgroundColor: AppColors.purpleColor,
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.purpleBorderColor,
                      offset: Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                  vertical: 10,
                  onPressButton: () {
                    Navigator.of(bottomSheetContext).pop();
                    _pickImage(ImageSource.gallery);
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_library_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Galeriden Seç',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(context, 'Kullanıcı oturumu bulunamadı.');
      return;
    }

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      CommonMessageBar.showError(context, 'Lütfen Ad ve Soyad alanlarını doldurun.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    String photoUrl = _currentPhotoUrl;

    if (_pickedImageFile != null) {
      try {
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('profile_photos')
            .child('${user.uid}.jpg');

        await storageRef.putFile(_pickedImageFile!);
        photoUrl = await storageRef.getDownloadURL();
      } catch (e) {
        debugPrint('Firebase Storage Yükleme Hatası: $e');
      }
    }

    if (!mounted) return;
    final teacherVm = context.read<TeacherProfileViewModel>();
    final currentTeacher = teacherVm.state.teacher;
    final branchLabel = MebCurriculumData.branchLabelForKey(_selectedBranchKey);
    final updatedTeacher = (currentTeacher ??
            TeacherModel(
              uid: user.uid,
              firstName: firstName,
              lastName: lastName,
              email: user.email ?? '',
              createdAt: DateTime.now(),
            ))
        .copyWith(
      firstName: firstName,
      lastName: lastName,
      subject: branchLabel,
      branchKey: _selectedBranchKey,
      schoolName: _schoolController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      photoUrl: photoUrl,
      consultationDays: _consultationDaysController.text.trim(),
      consultationHours: _consultationHoursController.text.trim(),
    );

    final success = await teacherVm.updateProfile(updatedTeacher);

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      CommonMessageBar.showError(
        context,
        'Profil bilgileriniz başarıyla güncellendi.',
      );
      if (context.canPop()) {
        context.pop();
      } else {
        Navigator.of(context).pop();
      }
    } else {
      CommonMessageBar.showError(
        context,
        'Profil güncellenirken hata oluştu. Lütfen tekrar deneyin.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  const Text(
                    'Profilimi Düzenle',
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
                    // Profil Fotoğrafı Seçim Kartı
                    Container(
                      padding: const EdgeInsets.all(16),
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
                      child: Row(
                        children: [
                          Stack(
                            children: [
                              if (_pickedImageFile != null)
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.secondaryColor,
                                      width: 2.5,
                                    ),
                                    image: DecorationImage(
                                      image: FileImage(_pickedImageFile!),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                )
                              else if (_currentPhotoUrl.isNotEmpty)
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.secondaryColor,
                                      width: 2.5,
                                    ),
                                    image: DecorationImage(
                                      image: NetworkImage(_currentPhotoUrl),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    color: AppColors.inactiveBorder,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.secondaryColor,
                                      width: 2.5,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14.0),
                                    child: SvgPicture.asset(
                                      AppAssets.defaultUserIcon,
                                      width: 40,
                                      height: 40,
                                    ),
                                  ),
                                ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Profil Fotoğrafı',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                  ),
                                ),
                                const SizedBox(height: 4),
                                CustomButton(
                                  minimumSize: const Size(0, 32),
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  borderRadius: 14,
                                  borderColor: AppColors.secondaryColor,
                                  borderWidth: 2,
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.secondaryColor,
                                  vertical: 4,
                                  horizontal: 12,
                                  onPressButton: _showImageSourceBottomSheet,
                                  child: const Text(
                                    'Fotoğraf Seç / Değiştir',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'Sora',
                                      color: AppColors.secondaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Kişisel & Mesleki Bilgiler Kartı
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
                            offset: Offset(2.5, 2.5),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kişisel ve Mesleki Bilgiler',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            controller: _firstNameController,
                            labelText: 'Ad',
                            hintText: 'Adınız',
                          ),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _lastNameController,
                            labelText: 'Soyad',
                            hintText: 'Soyadınız',
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Branş Seçimi (MEB Sabit Liste)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppColors.scaffoldColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.borderColor,
                                width: 2,
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedBranchKey,
                                isExpanded: true,
                                dropdownColor: AppColors.scaffoldColor,
                                items: MebCurriculumData.teacherBranches
                                    .map(
                                      (b) => DropdownMenuItem<String>(
                                        value: b.key,
                                        child: Text(
                                          b.label,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'Sora',
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _selectedBranchKey = val;
                                      _subjectController.text =
                                          MebCurriculumData.branchLabelForKey(
                                        val,
                                      );
                                    });
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _schoolController,
                            labelText: 'Okul Adı',
                            hintText: 'Örn: Atatürk İlkokulu',
                          ),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _phoneController,
                            labelText: 'Telefon Numarası',
                            hintText: 'Örn: 05xx xxx xx xx',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Veli Görüşme Saatleri Kartı
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.purpleBorderColor,
                          width: 2.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.purpleBorderColor,
                            offset: Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Veli Görüşme Saatleri Ayarı',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            controller: _consultationDaysController,
                            labelText: 'Görüşme Günleri',
                            hintText: 'Örn: Salı & Perşembe',
                          ),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _consultationHoursController,
                            labelText: 'Görüşme Saatleri',
                            hintText: 'Örn: 14:30 - 15:30',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Kaydet Butonu
                    CustomButton(
                      height: 50,
                      backgroundColor: AppColors.secondaryColor,
                      borderColor: AppColors.activeBorderColor,
                      borderWidth: 3,
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.activeBorderColor,
                          offset: Offset(3, 3),
                          blurRadius: 0,
                        ),
                      ],
                      isLoading: _isSaving,
                      onPressButton: _saveProfile,
                      child: const Text(
                        'Değişiklikleri Kaydet',
                        style: TextStyle(
                          fontSize: 16,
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
          ],
        ),
      ),
    );
  }
}
