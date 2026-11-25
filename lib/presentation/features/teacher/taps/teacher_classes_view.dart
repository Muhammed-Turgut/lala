import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_gallery_item_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:lala/presentation/widgets/dialogs/add_student_dialog.dart';
import 'package:lala/presentation/widgets/dialogs/create_class_dialog.dart';
import 'package:lala/presentation/widgets/home/instagram_gallery_post_card.dart';
import 'package:provider/provider.dart';

class TeacherClassesView extends StatefulWidget {
  const TeacherClassesView({super.key});

  @override
  State<TeacherClassesView> createState() => _TeacherClassesViewState();
}

class _TeacherClassesViewState extends State<TeacherClassesView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        context.read<TeacherProfileViewModel>().listenToProfile(user.uid);
        context.read<ClassViewModel>().loadTeacherClasses(user.uid);
      }
    });
  }

  void _showEditHomeworkBottomSheet(
      BuildContext context, ClassHomeworkModel? homework) {
    final courseController =
        TextEditingController(text: homework?.courseName ?? '');
    final descController =
        TextEditingController(text: homework?.description ?? '');
    final dueDateController =
        TextEditingController(text: homework?.dueDate ?? 'Yarın');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.scaffoldColor,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              border: Border(
                top: BorderSide(color: AppColors.activeBorderColor, width: 3),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      homework == null ? 'Yeni Ödev Yayınla' : 'Ödevi Düzenle',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(bottomSheetContext),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: courseController,
                  hintText: 'Ders Adı (Örn: 📐 Matematik)',
                  labelText: 'Ders Adı',
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: descController,
                  hintText: 'Ödev Açıklaması',
                  labelText: 'Ödev Açıklaması',
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: dueDateController,
                  hintText: 'Son Teslim Tarihi (Örn: Yarın)',
                  labelText: 'Son Teslim Tarihi',
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (homework != null) ...[
                      Expanded(
                        child: CustomButton(
                          onPressButton: () async {
                            final classId = context
                                    .read<ClassViewModel>()
                                    .state
                                    .selectedClassId ??
                                '';
                            await context.read<ClassViewModel>().deleteHomework(
                                  classId: classId,
                                  homeworkId: homework.id,
                                );
                            if (bottomSheetContext.mounted) {
                              Navigator.pop(bottomSheetContext);
                            }
                            if (context.mounted) {
                              CommonMessageBar.showError(
                                context,
                                'Ödev başarıyla silindi.',
                              );
                            }
                          },
                          height: 44,
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.turkishColor,
                          borderColor: AppColors.turkishBorderColor,
                          borderWidth: 2,
                          child: const Text(
                            'Ödevi Sil',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: CustomButton(
                        onPressButton: () async {
                          final course = courseController.text.trim();
                          final desc = descController.text.trim();
                          final due = dueDateController.text.trim();

                          if (course.isEmpty || desc.isEmpty) {
                            CommonMessageBar.showError(
                              context,
                              'Lütfen ders adı ve açıklama alanlarını doldurun.',
                            );
                            return;
                          }

                          final user = FirebaseAuth.instance.currentUser;
                          final classId = context
                                  .read<ClassViewModel>()
                                  .state
                                  .selectedClassId ??
                              '';

                          if (homework == null) {
                            if (user != null) {
                              await context.read<ClassViewModel>().addHomework(
                                    classId: classId,
                                    courseName: course,
                                    description: desc,
                                    dueDate: due.isEmpty ? 'Yarın' : due,
                                    teacherUid: user.uid,
                                  );
                            }
                          } else {
                            final updated = homework.copyWith(
                              courseName: course,
                              description: desc,
                              dueDate: due.isEmpty ? 'Yarın' : due,
                            );
                            await context.read<ClassViewModel>().updateHomework(
                                  classId: classId,
                                  homework: updated,
                                );
                          }

                          if (bottomSheetContext.mounted) {
                            Navigator.pop(bottomSheetContext);
                          }
                          if (context.mounted) {
                            CommonMessageBar.showError(
                              context,
                              homework == null
                                  ? 'Yeni ödev başarıyla yayınlandı.'
                                  : 'Ödev bilgileri güncellendi.',
                            );
                          }
                        },
                        height: 44,
                        backgroundColor: AppColors.secondaryColor,
                        borderColor: AppColors.activeBorderColor,
                        borderWidth: 2,
                        child: Text(
                          homework == null ? 'Ödev Yayınla' : 'Değişiklikleri Kaydet',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddGalleryPhotoBottomSheet(BuildContext context) {
    final titleController = TextEditingController();
    File? pickedFile;
    bool isUploading = false;
    final picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            Future<void> pickImage(ImageSource source) async {
              try {
                if (source == ImageSource.camera) {
                  await Permission.camera.request();
                } else {
                  await Permission.photos.request();
                }

                final XFile? image = await picker.pickImage(
                  source: source,
                  imageQuality: 80,
                  maxWidth: 1200,
                );

                if (image != null) {
                  setModalState(() {
                    pickedFile = File(image.path);
                  });
                }
              } catch (e) {
                if (context.mounted) {
                  CommonMessageBar.showError(
                    context,
                    'Görsel seçilirken hata oluştu: $e',
                  );
                }
              }
            }

            final viewInsetsBottom = MediaQuery.of(bottomSheetContext).viewInsets.bottom;
            final viewPaddingBottom = MediaQuery.of(bottomSheetContext).padding.bottom;
            final extraBottomPadding = viewInsetsBottom > 0 ? (viewInsetsBottom + 16) : (viewPaddingBottom + 16);

            return Container(
              padding: EdgeInsets.fromLTRB(20, 20, 20, extraBottomPadding),
              decoration: const BoxDecoration(
                color: AppColors.scaffoldColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Sınıf Galerisine Fotoğraf Ekle',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: titleController,
                    hintText: 'Fotoğraf Başlığı (Örn: Fen Dersi Deneyi)',
                    labelText: 'Açıklama / Başlık',
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Görsel Kaynağı Seçimi',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Sora',
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (pickedFile == null)
                    Column(
                      children: [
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
                          onPressButton: () => pickImage(ImageSource.camera),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Kameradan Çek',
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
                          onPressButton: () => pickImage(ImageSource.gallery),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.photo_library_rounded, color: Colors.white, size: 18),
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
                    )
                  else
                    Stack(
                      children: [
                        Container(
                          height: 160,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.activeBorderColor,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(
                              pickedFile!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: CircleAvatar(
                            backgroundColor: Colors.black54,
                            radius: 16,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                              onPressed: () {
                                setModalState(() {
                                  pickedFile = null;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 20),
                  CustomButton(
                    borderRadius: 16,
                    borderColor: pickedFile != null
                        ? AppColors.activeBorderColor
                        : AppColors.borderColor,
                    borderWidth: 2,
                    backgroundColor: pickedFile != null
                        ? AppColors.secondaryColor
                        : Colors.grey[300],
                    boxShadow: [
                      BoxShadow(
                        color: pickedFile != null
                            ? AppColors.activeBorderColor
                            : Colors.grey[400]!,
                        offset: const Offset(3, 3),
                        blurRadius: 0,
                      ),
                    ],
                    isLoading: isUploading,
                    onPressButton: (pickedFile == null || isUploading)
                        ? null
                        : () async {
                            final title = titleController.text.trim();
                            if (title.isEmpty) {
                              CommonMessageBar.showError(
                                context,
                                'Lütfen fotoğraf başlığı giriniz.',
                              );
                              return;
                            }

                            final user = FirebaseAuth.instance.currentUser;
                            if (user == null) return;

                            final teacher = context
                                .read<TeacherProfileViewModel>()
                                .state
                                .teacher;
                            final teacherName =
                                teacher?.fullName.isNotEmpty == true
                                    ? teacher!.fullName
                                    : (user.displayName ?? 'Öğretmen');
                            final teacherBranch = teacher?.subject ??
                                teacher?.title ??
                                'Ders Öğretmeni';
                            final classId = context
                                    .read<ClassViewModel>()
                                    .state
                                    .selectedClassId ??
                                '';

                            setModalState(() => isUploading = true);

                            final success = await context
                                .read<ClassViewModel>()
                                .uploadAndAddGalleryItem(
                                  classId: classId,
                                  imageFile: pickedFile!,
                                  teacherUid: user.uid,
                                  teacherName: teacherName,
                                  teacherBranch: teacherBranch,
                                  caption: title,
                                );

                            if (bottomSheetContext.mounted) {
                              setModalState(() => isUploading = false);
                              Navigator.pop(bottomSheetContext);
                            }
                            if (context.mounted) {
                              if (success) {
                                CommonMessageBar.showError(
                                  context,
                                  'Fotoğraf Firebase Storage\'a başarıyla yüklendi.',
                                );
                              } else {
                                CommonMessageBar.showError(
                                  context,
                                  'Fotoğraf yüklenirken hata oluştu.',
                                );
                              }
                            }
                          },
                    child: Text(
                      'Fotoğrafı Yükle ve Yayınla',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: pickedFile != null ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final classVm = context.watch<ClassViewModel>();
    final classes = classVm.state.classes;
    final selectedClassId = classVm.state.selectedClassId;

    final selectedClass = classes.cast<ClassModel?>().firstWhere(
          (c) => c?.id == selectedClassId,
          orElse: () => classes.isNotEmpty ? classes.first : null,
        );

    final homeworks = classVm.state.homeworks;
    final feeds = classVm.state.feeds;
    final gallery = classVm.state.gallery;
    final students = classVm.state.students;

    final className = selectedClass?.name ?? 'Sınıfım';
    final studentCount = '${selectedClass?.studentCount ?? students.length} Öğrenci';
    final inviteCode = selectedClass?.inviteCode ?? 'KOD-YOK';

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Sınıflarım ve Ders Yönetimi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Sınıf Seçici Çipleri
              _buildClassSelectorChips(classes, selectedClassId),
              const SizedBox(height: 16),

              // Sınıf Karatahtası Ödev Panosu ve Alt Butonları
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    _buildClassBlackboard(
                      className: className,
                      studentCount: studentCount,
                      homeworks: homeworks,
                    ),
                    const SizedBox(height: 12),
                    // Mor renkli + Sınıfa Öğrenci Ekle Butonu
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
                      onPressButton: selectedClass == null
                          ? null
                          : () => AddStudentDialog.show(
                                context,
                                classId: selectedClass.id,
                                className: selectedClass.name,
                              ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_add_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text(
                            '+ Sınıfa Öğrenci Ekle',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontFamily: 'Sora',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Mavi renkli Sınıf Davet Kodu Alanı
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: inviteCode));
                        CommonMessageBar.showError(
                          context,
                          'Sınıf davet kodu kopyalandı: $inviteCode',
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.mathColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.mathBorderColor,
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.mathBorderColor,
                              offset: Offset(2, 2),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.vpn_key_rounded, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Sınıf Davet Kodu: $inviteCode',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Sora',
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.copy_rounded, color: Colors.white70, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Sınıf Fotoğraf Galerisi Modülü
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildClassGallery(gallery),
              ),
              const SizedBox(height: 24),

              // Sınıf Duyuruları & Ödev Akışı
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Sınıf Duyuruları & Akış',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                '${feeds.length} Paylaşım',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Sora',
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CustomButton(
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                          vertical: 4,
                          horizontal: 10,
                          onPressButton: () =>
                              context.pushNamed('teacher_create_announcement'),
                          child: const Text(
                            '+ Yeni Duyuru',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontFamily: 'Sora',
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (feeds.isEmpty)
                      _buildEmptyStateCard('Henüz duyuru veya paylaşım eklenmedi.')
                    else
                      ...feeds.map(_buildFeedCard),
                    const SizedBox(height: 24),

                    // Sınıf Öğrenci Listesi
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sınıf Öğrencileri ve Veliler',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Sora',
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          '${students.length} Kayıtlı',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Sora',
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (students.isEmpty)
                      _buildEmptyStateCard('Sınıfta henüz kayıtlı öğrenci bulunmuyor.')
                    else
                      ...students.map(_buildStudentCard),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassSelectorChips(List<ClassModel> classes, String? selectedClassId) {
    return SizedBox(
      height: 40,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          ...classes.map((cls) {
            final isSelected = cls.id == selectedClassId;
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: GestureDetector(
                onTap: () {
                  context.read<ClassViewModel>().selectClass(cls.id);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.secondaryColor : AppColors.borderColor,
                      width: isSelected ? 3 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isSelected ? AppColors.secondaryColor : AppColors.borderColor,
                        offset: const Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      cls.name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: isSelected ? AppColors.secondaryColor : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          GestureDetector(
            onTap: () async {
              final newClass = await CreateClassDialog.show(context);
              if (newClass != null && mounted) {
                CommonMessageBar.showError(
                  context,
                  'Yeni sınıf (${newClass.name}) başarıyla oluşturuldu.',
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.secondaryColor.withAlpha(20),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.secondaryColor,
                  width: 2,
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add_rounded, color: AppColors.secondaryColor, size: 18),
                  SizedBox(width: 4),
                  Text(
                    'Yeni Sınıf',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassGallery(List<ClassGalleryItemModel> photos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sınıf Fotoğraf Galerisi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '${photos.length} Gönderi Paylaşıldı',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Sora',
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            CustomButton(
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              borderRadius: 16,
              borderColor: AppColors.pinkBorderColor,
              borderWidth: 2,
              backgroundColor: AppColors.pinkColor,
              boxShadow: const [
                BoxShadow(
                  color: AppColors.pinkBorderColor,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
              vertical: 4,
              horizontal: 14,
              onPressButton: () => _showAddGalleryPhotoBottomSheet(context),
              child: const Text(
                '+ Fotoğraf Ekle',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (photos.isEmpty)
          _buildEmptyStateCard('Bu sınıf için henüz fotoğraf yüklenmedi.')
        else
          SizedBox(
            height: 380,
            child: ListView.separated(
              clipBehavior: Clip.none,
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final item = photos[index];
                return SizedBox(
                  width: 320,
                  child: InstagramGalleryPostCard(
                    item: item,
                    onDelete: () async {
                      final classId = context.read<ClassViewModel>().state.selectedClassId;
                      if (classId != null && classId.isNotEmpty) {
                        await context.read<ClassViewModel>().deleteGalleryItem(
                              classId: classId,
                              itemId: item.id,
                            );
                        if (!mounted) return;
                        if (context.mounted) {
                          CommonMessageBar.showError(context, 'Fotoğraf silindi.');
                        }
                      }
                    },
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildClassBlackboard({
    required String className,
    required String studentCount,
    required List<ClassHomeworkModel> homeworks,
  }) {
    final displayedHomeworks = homeworks.take(2).toList();

    return SizedBox(
      width: double.infinity,
      height: 250,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(AppAssets.blackboardImage, fit: BoxFit.fill),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFFFF59D),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        className.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Color(0xFFFFF59D),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    Text(
                      studentCount,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Sora',
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white30, height: 12),
                const Text(
                  'YAYINLANAN ÖDEVLER',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.white,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                if (displayedHomeworks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Bu sınıf için yayınlanan ödev bulunmuyor.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Sora',
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  )
                else
                  ...displayedHomeworks.map(
                    (hw) => Padding(
                      padding: const EdgeInsets.only(bottom: 6.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '✏️ ',
                            style: TextStyle(fontSize: 12),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hw.courseName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: Color(0xFFFFFDE7),
                                  ),
                                ),
                                Text(
                                  hw.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Sora',
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              hw.dueDate,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Sora',
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () =>
                                _showEditHomeworkBottomSheet(context, hw),
                            child: const Padding(
                              padding: EdgeInsets.only(left: 4.0),
                              child: Icon(
                                Icons.edit_note_rounded,
                                color: Color(0xFFFFF59D),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Spacer(),
                CustomButton(
                  minimumSize: const Size(double.infinity, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                  vertical: 4,
                  horizontal: 10,
                  onPressButton: () =>
                      _showEditHomeworkBottomSheet(context, null),
                  child: const Text(
                    '+ Yeni Ödev Yayınla',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedCard(ClassFeedModel feed) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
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
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.purpleColor,
                child: Icon(
                  Icons.campaign_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feed.teacherName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      '${feed.teacherBranch} · ${feed.date}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Sora',
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Text(
            feed.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFamily: 'Sora',
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            feed.content,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              fontFamily: 'Sora',
              color: Colors.black87,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${feed.commentCount} Veli Yanıtı',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Sora',
                  color: AppColors.purpleColor,
                ),
              ),
              Row(
                children: [
                  CustomButton(
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    borderRadius: 16,
                    borderColor: AppColors.turkishBorderColor,
                    borderWidth: 2,
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.turkishColor,
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.turkishBorderColor,
                        offset: Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                    vertical: 2,
                    horizontal: 8,
                    onPressButton: () async {
                      final classId = context.read<ClassViewModel>().state.selectedClassId;
                      if (classId != null && classId.isNotEmpty) {
                        final success = await context.read<ClassViewModel>().deleteFeed(
                          classId: classId,
                          feedId: feed.id,
                        );
                        if (!mounted) return;
                        if (success) {
                          CommonMessageBar.showError(context, 'Duyuru kaldırıldı.');
                        } else {
                          CommonMessageBar.showError(context, 'Duyuru kaldırılırken hata oluştu.');
                        }
                      }
                    },
                    child: const Text(
                      'Duyuruyu Kaldır',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CustomButton(
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                    vertical: 2,
                    horizontal: 8,
                    onPressButton: () => context.pushNamed(
                      'teacher_create_announcement',
                      extra: feed,
                    ),
                    child: const Text(
                      'İncele / Düzenle',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontFamily: 'Sora',
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(StudentModel student) {
    final avatar = student.firstName.isNotEmpty
        ? student.firstName[0].toUpperCase()
        : 'S';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.borderColor,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.secondaryColor.withAlpha(30),
            child: Text(
              avatar,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'Sora',
                color: AppColors.secondaryColor,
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                  ),
                ),
                Text(
                  student.studentNo != null
                      ? 'Okul No: ${student.studentNo}'
                      : 'Kayıtlı Öğrenci',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Sora',
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderColor,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey,
            fontFamily: 'Sora',
          ),
        ),
      ),
    );
  }
}
