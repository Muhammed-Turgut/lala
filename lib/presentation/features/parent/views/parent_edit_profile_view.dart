import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:permission_handler/permission_handler.dart';

class ParentEditProfileView extends StatefulWidget {
  const ParentEditProfileView({super.key});

  @override
  State<ParentEditProfileView> createState() => _ParentEditProfileViewState();
}

class _ParentEditProfileViewState extends State<ParentEditProfileView> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  File? _pickedImageFile;
  String _currentPhotoUrl = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;

    _currentPhotoUrl = user?.photoURL ?? '';
    _nameController = TextEditingController(
      text: user?.displayName ?? 'Zeynep Yılmaz',
    );
    _emailController = TextEditingController(
      text: user?.email ?? 'zeynep.yilmaz@gmail.com',
    );
    _phoneController = TextEditingController(text: '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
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

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      CommonMessageBar.showError(context, 'Lütfen Ad ve Soyad alanını doldurun.');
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

    try {
      await user.updateDisplayName(name);
      if (photoUrl.isNotEmpty) {
        await user.updatePhotoURL(photoUrl);
      }
    } catch (_) {}

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    CommonMessageBar.showError(
      context,
      'Profil bilgileriniz başarıyla güncellendi.',
    );
    if (context.canPop()) {
      context.pop();
    } else {
      Navigator.of(context).pop();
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
                    'Veli Profilimi Düzenle',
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

                    // Kişisel Bilgiler Kartı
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
                            'Kişisel Bilgiler',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            controller: _nameController,
                            labelText: 'Ad Soyad',
                            hintText: 'Adınız ve Soyadınız',
                          ),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _emailController,
                            labelText: 'E-posta Adresi',
                            hintText: 'E-posta adresiniz',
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
                    const SizedBox(height: 18),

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
