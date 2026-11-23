import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';

class TeacherClassesView extends StatefulWidget {
  const TeacherClassesView({super.key});

  @override
  State<TeacherClassesView> createState() => _TeacherClassesViewState();
}

class _TeacherClassesViewState extends State<TeacherClassesView> {
  int _selectedClassIndex = 0;

  static const List<String> _teacherClasses = [
    '4-A Sınıfı (Sınıf Öğr.)',
    '2-B Matematik',
    '3-C Matematik',
  ];

  static const Map<int, List<ClassHomeworkModel>> _classHomeworks = {
    0: [
      ClassHomeworkModel(
        id: 'th1',
        courseName: '📐 Matematik',
        description: 'Kesirler - Sayfa 42-45 Alıştırmaları',
        dueDate: 'Yarın',
      ),
      ClassHomeworkModel(
        id: 'th2',
        courseName: '📖 Türkçe',
        description: 'Okuma Parçası Soruları - Sayfa 18',
        dueDate: 'Cuma',
      ),
    ],
    1: [
      ClassHomeworkModel(
        id: 'th3',
        courseName: '📐 Matematik',
        description: 'Çarpım Tablosu Tekrar Çalışması',
        dueDate: 'Pazartesi',
      ),
    ],
    2: [],
  };

  static const Map<int, List<ClassFeedModel>> _classFeeds = {
    0: [
      ClassFeedModel(
        id: 'tf1',
        title: 'Müze Gezisi Veli İzin Formları',
        content:
            'Değerli velilerimiz, müze gezisi izin belgelerini en geç cuma gününe kadar tamamlayıp iletmenizi rica ederim.',
        teacherName: 'Canan Arslan',
        teacherBranch: 'Sınıf Öğretmeni',
        date: '2 saat önce',
      ),
    ],
    1: [],
    2: [],
  };

  @override
  Widget build(BuildContext context) {
    final currentHomeworks = _classHomeworks[_selectedClassIndex] ?? [];
    final currentFeeds = _classFeeds[_selectedClassIndex] ?? [];

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Sınıflarım',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Sora',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildClassSelector(),
            const SizedBox(height: 16),
            _buildClassBlackboard(currentHomeworks),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sınıf Akışı & Duyurular',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Sora',
                  ),
                ),
                CustomButton(
                  onPressButton: () {},
                  width: 120,
                  height: 36,
                  child: const Text(
                    '+ Yeni Duyuru',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'Sora',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (currentFeeds.isEmpty)
              _buildEmptyFeedCard()
            else
              ...currentFeeds.map(_buildFeedCard),
          ],
        ),
      ),
    );
  }

  Widget _buildClassSelector() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _teacherClasses.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedClassIndex == index;
          return ChoiceChip(
            label: Text(
              _teacherClasses[index],
              style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
            selected: isSelected,
            selectedColor: AppColors.secondaryColor,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected
                  ? AppColors.activeBorderColor
                  : AppColors.borderColor,
            ),
            onSelected: (_) {
              setState(() {
                _selectedClassIndex = index;
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildClassBlackboard(List<ClassHomeworkModel> homeworks) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.activeBorderColor, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                AppAssets.blackboardImage,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _teacherClasses[_selectedClassIndex],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Sora',
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(40),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${homeworks.length} Aktif Ödev',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontFamily: 'Sora',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white30, height: 20),
                  if (homeworks.isEmpty)
                    const Text(
                      'Bu sınıf için henüz ödev eklenmedi.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontFamily: 'Sora',
                      ),
                    )
                  else
                    ...homeworks.map(
                      (hw) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          children: [
                            const Text(
                              '✏️ ',
                              style: TextStyle(fontSize: 14),
                            ),
                            Expanded(
                              child: Text(
                                '${hw.courseName}: ${hw.description}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontFamily: 'Sora',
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
          ],
        ),
      ),
    );
  }

  Widget _buildFeedCard(ClassFeedModel feed) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.secondaryColor,
                radius: 16,
                child: Text(
                  feed.teacherName.isNotEmpty ? feed.teacherName[0] : 'Ö',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feed.teacherName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Sora',
                      ),
                    ),
                    Text(
                      feed.date,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontFamily: 'Sora',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            feed.title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              fontFamily: 'Sora',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            feed.content,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade800,
              fontFamily: 'Sora',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFeedCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inactiveBorder),
      ),
      child: const Text(
        'Henüz duyuru veya paylaşım bulunmuyor.',
        style: TextStyle(
          color: Colors.grey,
          fontFamily: 'Sora',
        ),
      ),
    );
  }
}
