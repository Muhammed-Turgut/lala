import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';

class ParentLearnView extends StatefulWidget {
  const ParentLearnView({super.key});

  @override
  State<ParentLearnView> createState() => _ParentLearnViewState();
}

class _ParentLearnViewState extends State<ParentLearnView> {
  int _selectedStudentIndex = 0;
  int _selectedCourseIndex = 0;

  static const _students = [
    (name: 'Zeynep Yılmaz', grade: '4. Sınıf A Şubesi', avatar: 'Z'),
    (name: 'Ahmet Yılmaz', grade: '2. Sınıf B Şubesi', avatar: 'A'),
  ];

  static const _studentCourses = {
    0: [
      (
        name: 'Matematik',
        progress: 0.82,
        currentUnit: '1. KISIM, 3. ÜNİTE',
        currentUnitTitle: 'Kesirler ve Kesirlerle İşlemler',
        roadmapUnits: [
          (title: 'Doğal Sayılarla İşlemler', status: 'completed', stars: 3),
          (title: 'Temel Kesir Kavramı', status: 'completed', stars: 3),
          (
            title: 'Kesirlerle İşlemler (Aktif)',
            status: 'active',
            stars: 2,
          ),
          (title: 'Geometrik Cisimler', status: 'locked', stars: 0),
          (title: 'Ondalık Gösterimler', status: 'locked', stars: 0),
        ],
        completedGains: [
          'Doğal Sayılarla İşlemler (%95)',
          'Kesirler ve Kesirlerle İşlemler (%80)',
          'Geometrik Cisimler (%90)',
        ],
        needsSupport: ['Ondalık Gösterimler (Pratik Yapılmalı)'],
        teacherNote:
            'Ondalık gösterimler konusunda birkaç örnek soru çözerek destek olabilirsiniz.',
        teacherName: 'Ahmet Yılmaz',
        teacherBranch: 'Matematik Öğretmeni',
        date: '22 Kasım 2026',
      ),
      (
        name: 'Türkçe',
        progress: 0.88,
        currentUnit: '2. KISIM, 1. ÜNİTE',
        currentUnitTitle: 'Paragraf ve Anlam Bilgisi',
        roadmapUnits: [
          (title: 'Sözcükte Anlam', status: 'completed', stars: 3),
          (title: 'Cümlede Anlam', status: 'completed', stars: 3),
          (
            title: 'Paragrafın Anlamı ve Yorumu (Aktif)',
            status: 'active',
            stars: 2,
          ),
          (title: 'Yazım Kuralları', status: 'locked', stars: 0),
        ],
        completedGains: [
          'Paragrafın Anlamı ve Yorumu (%90)',
          'Sözcükte Anlam (%85)',
          'Yazım Kuralları (%90)',
        ],
        needsSupport: ['Noktalama İşaretleri (Tekrar Edilmeli)'],
        teacherNote:
            'Kitap okuma alışkanlığı çok iyi düzeyde, noktalama kurallarına biraz daha dikkat edebiliriz.',
        teacherName: 'Fatma Demir',
        teacherBranch: 'Türkçe Öğretmeni',
        date: '21 Kasım 2026',
      ),
      (
        name: 'Fen Bilimleri',
        progress: 0.75,
        currentUnit: '1. KISIM, 2. ÜNİTE',
        currentUnitTitle: 'Kuvvet ve Hareket',
        roadmapUnits: [
          (title: 'Güneş, Dünya ve Ay', status: 'completed', stars: 3),
          (title: 'Beş Duyumuz', status: 'completed', stars: 3),
          (title: 'Kuvvetin Etkileri (Aktif)', status: 'active', stars: 1),
          (title: 'Mıknatısların Kuvveti', status: 'locked', stars: 0),
        ],
        completedGains: [
          'Güneş, Dünya ve Ay (%85)',
          'Beş Duyumuz (%80)',
        ],
        needsSupport: ['Kuvvetin Etkileri (Deneylerle Pekiştirilmeli)'],
        teacherNote:
            'Fen dersine katılımı yüksek, kuvvet ve hareket konusunu günlük hayat örnekleriyle pekiştirebiliriz.',
        teacherName: 'Mehmet Kaya',
        teacherBranch: 'Fen Bilimleri Öğretmeni',
        date: '20 Kasım 2026',
      ),
      (
        name: 'Sosyal Bilgiler',
        progress: 0.90,
        currentUnit: '3. KISIM, 1. ÜNİTE',
        currentUnitTitle: 'Kültür ve Miras',
        roadmapUnits: [
          (title: 'Benim Eşsiz Yuvam', status: 'completed', stars: 3),
          (title: 'Geçmişimi Öğreniyorum', status: 'completed', stars: 3),
          (title: 'Millî Kültürümüz (Aktif)', status: 'active', stars: 3),
        ],
        completedGains: [
          'Benim Eşsiz Yuvam (%95)',
          'Geçmişimi Öğreniyorum (%90)',
          'Millî Kültürümüz (%85)',
        ],
        needsSupport: <String>[],
        teacherNote:
            'Sosyal bilgiler dersindeki ilgi ve bilgisi harika, tebrik ederim.',
        teacherName: 'Ayşe Çelik',
        teacherBranch: 'Sosyal Bilgiler Öğretmeni',
        date: '19 Kasım 2026',
      ),
    ],
    1: [
      (
        name: 'Hayat Bilgisi',
        progress: 0.92,
        currentUnit: '1. KISIM, 1. ÜNİTE',
        currentUnitTitle: 'Okulumuzda Hayat',
        roadmapUnits: [
          (title: 'Okulumuzda Hayat (Aktif)', status: 'active', stars: 3),
          (title: 'Evimizde Hayat', status: 'locked', stars: 0),
        ],
        completedGains: [
          'Okulumuzda Hayat (%95)',
          'Evimizde Hayat (%90)',
        ],
        needsSupport: <String>[],
        teacherNote: 'Harika bir uyum ve katılım gösteriyor.',
        teacherName: 'Canan Arslan',
        teacherBranch: 'Sınıf Öğretmeni',
        date: '22 Kasım 2026',
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final courses = _studentCourses[_selectedStudentIndex] ?? [];
    if (_selectedCourseIndex >= courses.length) {
      _selectedCourseIndex = 0;
    }
    final currentCourse = courses.isNotEmpty
        ? courses[_selectedCourseIndex]
        : null;
    final courseImage = currentCourse != null
        ? AppAssets.getCourseImage(currentCourse.name)
        : null;
    final student = _students[_selectedStudentIndex];

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        title: const Text(
          'Öğrenme',
          style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildHeaderBar(),
            ),
            const SizedBox(height: 24),
            // Öğrenci Seçici (Multi-Child Selector)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Öğrenci Seçimi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                  fontFamily: 'Sora',
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 65,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _students.length,
                itemBuilder: (context, index) {
                  final s = _students[index];
                  final isSelected = index == _selectedStudentIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedStudentIndex = index;
                        _selectedCourseIndex = 0;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(
                        right: 12,
                        top: 2,
                        bottom: 2,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.secondaryColor
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.activeBorderColor
                              : AppColors.borderColor,
                          width: isSelected ? 3 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? AppColors.activeBorderColor
                                : AppColors.borderColor,
                            offset: const Offset(2, 2),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: isSelected
                                ? Colors.white
                                : AppColors.secondaryColor.withOpacity(0.1),
                            child: Text(
                              s.avatar,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? AppColors.secondaryColor
                                    : Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                              Text(
                                s.grade,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isSelected
                                      ? Colors.white70
                                      : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                '${student.name} - Dersler ve Genel İlerleme',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Yatay ders kartları
            SizedBox(
              height: 90,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  final course = courses[index];
                  final isSelected = index == _selectedCourseIndex;
                  return _buildLessonsItem(
                    isSelected: isSelected,
                    index: index,
                    name: course.name,
                    progress: course.progress,
                  );
                },
              ),
            ),
            if (currentCourse != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              const SizedBox(height: 24),
              // Duolingo Tarzı Aktif Ünite Banner'ı
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.approveColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.approveBorderColor,
                    width: 3,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.approveBorderColor,
                      offset: Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentCourse.currentUnit,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.white,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currentCourse.currentUnitTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (courseImage != null)
                      Image.asset(
                        courseImage,
                        height: 95,
                        width: 95,
                        fit: BoxFit.contain,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // İlerleme Yolu (Roadmap / Checkpoints)
              const Text(
                'Ünite İlerleme Yolu (Roadmap)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderColor, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.borderColor,
                      offset: Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  children: List.generate(
                    currentCourse.roadmapUnits.length,
                    (index) {
                      final unit = currentCourse.roadmapUnits[index];
                      final isCompleted = unit.status == 'completed';
                      final isActive = unit.status == 'active';
                      final isLocked = unit.status == 'locked';

                      Color badgeColor = Colors.grey;
                      IconData badgeIcon = Icons.lock;
                      if (isCompleted) {
                        badgeColor = Colors.green;
                        badgeIcon = Icons.check;
                      } else if (isActive) {
                        badgeColor = AppColors.secondaryColor;
                        badgeIcon = Icons.star;
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: badgeColor.withOpacity(0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: badgeColor,
                                  width: 2.5,
                                ),
                              ),
                              child: Icon(badgeIcon, color: badgeColor, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    unit.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: isActive
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      fontFamily: 'Sora',
                                      color: isLocked
                                          ? Colors.grey
                                          : Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    isCompleted
                                        ? 'Tamamlandı'
                                        : isActive
                                            ? 'Şu an çalışılıyor'
                                            : 'Kilitli',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isCompleted
                                          ? Colors.green
                                          : isActive
                                              ? AppColors.secondaryColor
                                              : Colors.grey,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (unit.stars > 0)
                              Row(
                                children: List.generate(
                                  unit.stars,
                                  (_) => const Icon(
                                    Icons.star_rounded,
                                    color: Colors.amber,
                                    size: 18,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '${currentCourse.name} - Detaylı Kazanımlar',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Sora',
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.purpleBorderColor,
                    width: 2,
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
                    const Row(
                      children: [
                        Icon(Icons.check_circle_outline, color: Colors.green),
                        SizedBox(width: 8),
                        Text(
                          'Tamamlanan Kazanımlar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Sora',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...currentCourse.completedGains.map(
                      (gain) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.arrow_right,
                              size: 20,
                              color: Colors.green,
                            ),
                            Expanded(
                              child: Text(
                                gain,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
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
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.activeBorderColor,
                    width: 2,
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
                    const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.activeBorderColor,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Destek Gereken Konular',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Sora',
                            color: AppColors.activeBorderColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (currentCourse.needsSupport.isEmpty)
                      const Text(
                        'Bu derste şu an destek gereken konu bulunmuyor. Harika!',
                        style: TextStyle(fontSize: 14, color: Colors.black54),
                      )
                    else
                      ...currentCourse.needsSupport.map(
                        (support) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 20,
                                color: AppColors.activeBorderColor,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  support,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.activeBorderColor,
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
              const SizedBox(height: 16),
              // Zenginleştirilmiş Öğretmen Notu Kartı
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderColor, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.borderColor,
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
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.secondaryColor,
                              child: Icon(
                                Icons.school,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentCourse.teacherName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                  ),
                                ),
                                Text(
                                  currentCourse.teacherBranch,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          currentCourse.date,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Öğretmen Değerlendirmesi & Tavsiye',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Sora',
                        color: AppColors.secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      currentCourse.teacherNote,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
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

  Widget _buildHeaderBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.secondaryColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.secondaryColor,
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Öğrenme ve Kazanım',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Çocuğunuzun ders ilerlemesini, ünite yolunu ve öğretmen tavsiyelerini takip edin.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black.withOpacity(0.9),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            AppAssets.learnHeaderBarImage,
            height: 120,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }

  Widget _buildLessonsItem({
    required bool isSelected,
    required int index,
    required String name,
    required double progress,
  }) {
    final courseColor = AppColors.getCourseColor(name);
    final courseBorderColor = AppColors.getCourseBorderColor(name);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCourseIndex = index;
        });
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(
          right: 12,
          bottom: 4,
          top: 2,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? courseColor : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? courseBorderColor
                : AppColors.borderColor,
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? courseBorderColor
                  : AppColors.borderColor,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                fontFamily: 'Sora',
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: isSelected
                    ? Colors.white24
                    : AppColors.inactiveBorder,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isSelected ? Colors.white : courseColor,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '%${(progress * 100).toInt()} Tamamlandı',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white70 : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
}
