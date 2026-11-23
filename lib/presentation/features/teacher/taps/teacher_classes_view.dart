import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';

class TeacherClassesView extends StatefulWidget {
  const TeacherClassesView({super.key});

  @override
  State<TeacherClassesView> createState() => _TeacherClassesViewState();
}

class _TeacherClassesViewState extends State<TeacherClassesView> {
  int _selectedClassIndex = 0;

  static const List<({String name, String grade, String studentCount})>
      _teacherClasses = [
    (name: '4-A Sınıfı', grade: 'Sınıf Öğretmenliği', studentCount: '24 Öğrenci'),
    (name: '2-B Matematik', grade: 'Ders Öğretmeni', studentCount: '20 Öğrenci'),
    (name: '3-C Matematik', grade: 'Ders Öğretmeni', studentCount: '22 Öğrenci'),
  ];

  late Map<int, List<ClassHomeworkModel>> _classHomeworks;
  late Map<int, List<ClassFeedModel>> _classFeeds;

  @override
  void initState() {
    super.initState();
    _classHomeworks = {
      0: [
        const ClassHomeworkModel(
          id: 'th1',
          courseName: '📐 Matematik',
          description: 'Kesirler - Sayfa 42-45 Alıştırmaları',
          dueDate: 'Yarın',
          isCompleted: true,
        ),
        const ClassHomeworkModel(
          id: 'th2',
          courseName: '📖 Türkçe',
          description: 'Okuma Parçası Soruları - Sayfa 18',
          dueDate: 'Cuma',
          isCompleted: false,
        ),
      ],
      1: [
        const ClassHomeworkModel(
          id: 'th3',
          courseName: '📐 Matematik',
          description: 'Çarpım Tablosu Tekrar Çalışması',
          dueDate: 'Pazartesi',
          isCompleted: false,
        ),
      ],
      2: [],
    };

    _classFeeds = {
      0: [
        const ClassFeedModel(
          id: 'tf1',
          title: 'Müze Gezisi Veli İzin Formları',
          content:
              'Değerli velilerimiz, müze gezisi izin belgelerini en geç cuma gününe kadar tamamlayıp iletmenizi rica ederim.',
          teacherName: 'Canan Arslan',
          teacherBranch: 'Sınıf Öğretmeni',
          date: '2 saat önce',
          commentCount: 5,
        ),
        const ClassFeedModel(
          id: 'tf2',
          title: 'Kesirlerle İşlemler Çözüm Örneği',
          content:
              'Kesirlerde toplama alıştırmalarında zorlanan öğrenciler için adım adım çözüm örneği hazırlanmıştır.',
          teacherName: 'Canan Arslan',
          teacherBranch: 'Sınıf Öğretmeni',
          date: 'Dün',
          commentCount: 3,
        ),
      ],
      1: [
        const ClassFeedModel(
          id: 'tf3',
          title: '2-B Ritmik Saymalar Etkinliği',
          content:
              'Sevgili veliler, yarınki Matematik dersimiz için boya kalemlerini hazırlamanızı rica ederim.',
          teacherName: 'Canan Arslan',
          teacherBranch: 'Ders Öğretmeni',
          date: 'Dün',
          commentCount: 2,
        ),
      ],
      2: [],
    };
  }

  static const Map<
          int,
          List<
              ({
                String studentName,
                String parentName,
                String avatar,
                bool isAbsentToday
              })>> _classStudents = {
    0: [
      (
        studentName: 'Zeynep Yılmaz',
        parentName: 'Ayşe Yılmaz',
        avatar: 'Z',
        isAbsentToday: false
      ),
      (
        studentName: 'Ali Demir',
        parentName: 'Mehmet Demir',
        avatar: 'A',
        isAbsentToday: true
      ),
      (
        studentName: 'Can Öztürk',
        parentName: 'Fatma Öztürk',
        avatar: 'C',
        isAbsentToday: false
      ),
    ],
    1: [
      (
        studentName: 'Ahmet Kaya',
        parentName: 'Selin Kaya',
        avatar: 'A',
        isAbsentToday: false
      ),
      (
        studentName: 'Elif Şahin',
        parentName: 'Hasan Şahin',
        avatar: 'E',
        isAbsentToday: false
      ),
    ],
    2: [
      (
        studentName: 'Emre Çelik',
        parentName: 'Deniz Çelik',
        avatar: 'E',
        isAbsentToday: false
      ),
    ],
  };

  static const Map<
          int,
          List<
              ({
                String id,
                String title,
                String date,
                String imageAsset
              })>> _classGalleries = {
    0: [
      (
        id: 'g1',
        title: 'Müze Gezisi Hatırası',
        date: '22 Kasım 2026',
        imageAsset: AppAssets.schoolImage1,
      ),
      (
        id: 'g2',
        title: 'Sınıf İçi Veli Buluşması',
        date: '20 Kasım 2026',
        imageAsset: AppAssets.schoolImage2,
      ),
      (
        id: 'g3',
        title: 'Matematik Deneme Sınavı',
        date: '18 Kasım 2026',
        imageAsset: AppAssets.schoolImage3,
      ),
    ],
    1: [
      (
        id: 'g4',
        title: 'Ritmik Sayma Etkinliği',
        date: '21 Kasım 2026',
        imageAsset: AppAssets.schoolImage4,
      ),
      (
        id: 'g5',
        title: 'Akıl Oyunları Dersi',
        date: '19 Kasım 2026',
        imageAsset: AppAssets.schoolImage5,
      ),
    ],
    2: [],
  };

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
                          onPressButton: () {
                            setState(() {
                              _classHomeworks[_selectedClassIndex]
                                  ?.removeWhere((item) => item.id == homework.id);
                            });
                            Navigator.pop(bottomSheetContext);
                            CommonMessageBar.showError(
                              context,
                              'Ödev başarıyla silindi.',
                            );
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
                        onPressButton: () {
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

                          setState(() {
                            final currentList =
                                _classHomeworks[_selectedClassIndex] ?? [];
                            if (homework == null) {
                              currentList.add(
                                ClassHomeworkModel(
                                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                                  courseName: course,
                                  description: desc,
                                  dueDate: due.isEmpty ? 'Yarın' : due,
                                ),
                              );
                            } else {
                              final index = currentList
                                  .indexWhere((item) => item.id == homework.id);
                              if (index != -1) {
                                currentList[index] = ClassHomeworkModel(
                                  id: homework.id,
                                  courseName: course,
                                  description: desc,
                                  dueDate: due.isEmpty ? 'Yarın' : due,
                                  isCompleted: homework.isCompleted,
                                );
                              }
                            }
                            _classHomeworks[_selectedClassIndex] = currentList;
                          });

                          Navigator.pop(bottomSheetContext);
                          CommonMessageBar.showError(
                            context,
                            homework == null
                                ? 'Yeni ödev başarıyla yayınlandı.'
                                : 'Ödev bilgileri güncellendi.',
                          );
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

  void _showEditFeedBottomSheet(
      BuildContext context, ClassFeedModel? feed) {
    final titleController =
        TextEditingController(text: feed?.title ?? '');
    final contentController =
        TextEditingController(text: feed?.content ?? '');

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
                top: BorderSide(color: AppColors.purpleBorderColor, width: 3),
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
                      feed == null ? 'Yeni Duyuru Yayınla' : 'Duyuruyu Düzenle',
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
                  controller: titleController,
                  hintText: 'Duyuru Başlığı (Örn: Müze Gezisi Formları)',
                  labelText: 'Duyuru Başlığı',
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: contentController,
                  hintText: 'Duyuru Detayı ve Açıklaması',
                  labelText: 'Duyuru Detayı',
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (feed != null) ...[
                      Expanded(
                        child: CustomButton(
                          onPressButton: () {
                            setState(() {
                              _classFeeds[_selectedClassIndex]
                                  ?.removeWhere((item) => item.id == feed.id);
                            });
                            Navigator.pop(bottomSheetContext);
                            CommonMessageBar.showError(
                              context,
                              'Duyuru başarıyla silindi.',
                            );
                          },
                          height: 44,
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.turkishColor,
                          borderColor: AppColors.turkishBorderColor,
                          borderWidth: 2,
                          child: const Text(
                            'Duyuruyu Sil',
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
                        onPressButton: () {
                          final title = titleController.text.trim();
                          final content = contentController.text.trim();

                          if (title.isEmpty || content.isEmpty) {
                            CommonMessageBar.showError(
                              context,
                              'Lütfen duyuru başlığını ve içeriğini doldurun.',
                            );
                            return;
                          }

                          setState(() {
                            final currentList =
                                _classFeeds[_selectedClassIndex] ?? [];
                            if (feed == null) {
                              currentList.insert(
                                0,
                                ClassFeedModel(
                                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                                  title: title,
                                  content: content,
                                  teacherName: 'Canan Arslan',
                                  teacherBranch: _teacherClasses[_selectedClassIndex].grade,
                                  date: 'Az önce',
                                ),
                              );
                            } else {
                              final index = currentList
                                  .indexWhere((item) => item.id == feed.id);
                              if (index != -1) {
                                currentList[index] = ClassFeedModel(
                                  id: feed.id,
                                  title: title,
                                  content: content,
                                  teacherName: feed.teacherName,
                                  teacherBranch: feed.teacherBranch,
                                  date: feed.date,
                                  commentCount: feed.commentCount,
                                );
                              }
                            }
                            _classFeeds[_selectedClassIndex] = currentList;
                          });

                          Navigator.pop(bottomSheetContext);
                          CommonMessageBar.showError(
                            context,
                            feed == null
                                ? 'Yeni duyuru başarıyla yayınlandı.'
                                : 'Duyuru bilgileri güncellendi.',
                          );
                        },
                        height: 44,
                        backgroundColor: AppColors.purpleColor,
                        borderColor: AppColors.purpleBorderColor,
                        borderWidth: 2,
                        child: Text(
                          feed == null ? 'Duyuruyu Yayınla' : 'Değişiklikleri Kaydet',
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

  @override
  Widget build(BuildContext context) {
    final currentClass = _teacherClasses[_selectedClassIndex];
    final homeworks = _classHomeworks[_selectedClassIndex] ?? [];
    final feeds = _classFeeds[_selectedClassIndex] ?? [];
    final students = _classStudents[_selectedClassIndex] ?? [];
    final gallery = _classGalleries[_selectedClassIndex] ?? [];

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
              _buildClassSelectorChips(),
              const SizedBox(height: 16),

              // Sınıf Karatahtası Ödev Panosu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildClassBlackboard(
                  className: currentClass.name,
                  studentCount: currentClass.studentCount,
                  homeworks: homeworks,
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
                              _showEditFeedBottomSheet(context, null),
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

                    // Sınıf Öğrenci Listesi ve Veli İletişimi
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
                      _buildEmptyStateCard('Sınıfta kayıtlı öğrenci bulunmuyor.')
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

  Widget _buildClassSelectorChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _teacherClasses.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = index == _selectedClassIndex;
          final cls = _teacherClasses[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedClassIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.secondaryColor
                      : AppColors.borderColor,
                  width: isSelected ? 3 : 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? AppColors.secondaryColor
                        : AppColors.borderColor,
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
                    color: isSelected
                        ? AppColors.secondaryColor
                        : Colors.black87,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildClassGallery(
    List<
            ({
              String id,
              String title,
              String date,
              String imageAsset
            })>
        photos,
  ) {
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
                  '${photos.length} Fotoğraf Yüklendi',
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
              onPressButton: () {
                CommonMessageBar.showError(
                  context,
                  '${_teacherClasses[_selectedClassIndex].name} galerisine fotoğraf ekleme alanı açılıyor...',
                );
              },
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
            height: 180,
            child: ListView.separated(
              clipBehavior: Clip.none,
              padding: const EdgeInsets.only(bottom: 8, right: 8, left: 2, top: 2),
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = photos[index];
                return Container(
                  width: 170,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.pinkBorderColor,
                      width: 3,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.pinkBorderColor,
                        offset: Offset(3, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            item.imageAsset,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: ClipRect(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withAlpha(140),
                                      Colors.white.withAlpha(240),
                                    ],
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: 'Sora',
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.date,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Sora',
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
                Row(
                  children: [
                    CustomButton(
                      minimumSize: const Size(160, 32),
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
                      horizontal: 16,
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
        border: Border.all(color: AppColors.purpleBorderColor, width: 3),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    feed.teacherName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                    ),
                  ),
                  Text(
                    feed.teacherBranch,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: 'Sora',
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              Text(
                feed.date,
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'Sora',
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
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
              CustomButton(
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                borderRadius: 20,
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
                horizontal: 12,
                onPressButton: () => _showEditFeedBottomSheet(context, feed),
                child: const Text(
                  'İncele / Düzenle',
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
        ],
      ),
    );
  }

  Widget _buildStudentCard(
    ({
      String studentName,
      String parentName,
      String avatar,
      bool isAbsentToday
    }) student,
  ) {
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
            backgroundColor: student.isAbsentToday
                ? AppColors.turkishColor.withAlpha(30)
                : AppColors.secondaryColor.withAlpha(30),
            child: Text(
              student.avatar,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: 'Sora',
                color: student.isAbsentToday
                    ? AppColors.turkishColor
                    : AppColors.secondaryColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        student.studentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                        ),
                      ),
                    ),
                    if (student.isAbsentToday) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.turkishColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'BUGÜN YOK',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Sora',
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Veli: ${student.parentName}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Sora',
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
            borderColor: AppColors.mathBorderColor,
            borderWidth: 2,
            backgroundColor: AppColors.mathColor,
            boxShadow: const [
              BoxShadow(
                color: AppColors.mathBorderColor,
                offset: Offset(2, 2),
                blurRadius: 0,
              ),
            ],
            vertical: 4,
            horizontal: 12,
            onPressButton: () {},
            child: const Text(
              'Velisine Mesaj At',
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
    );
  }

  Widget _buildEmptyStateCard(String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.inactiveBorder, width: 2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.grey,
          fontFamily: 'Sora',
          fontSize: 13,
        ),
      ),
    );
  }
}
