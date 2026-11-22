import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/schedule_item_model.dart';
import 'package:lala/presentation/widgets/home/schedule_card_widget.dart';

class ScheduleSectionWidget extends StatefulWidget {
  const ScheduleSectionWidget({super.key});

  @override
  State<ScheduleSectionWidget> createState() => _ScheduleSectionWidgetState();
}

class _ScheduleSectionWidgetState extends State<ScheduleSectionWidget> {
  int _selectedStudentIndex = 0;
  int _selectedDayIndex = 2; // Default to Çarşamba (mid-week)

  static const _students = [
    (name: 'Zeynep Yılmaz', grade: '4. Sınıf A Şubesi', avatar: 'Z'),
    (name: 'Ahmet Yılmaz', grade: '2. Sınıf B Şubesi', avatar: 'A'),
  ];

  static const _days = [
    (name: 'Pazartesi', short: 'Pzt'),
    (name: 'Salı', short: 'Sal'),
    (name: 'Çarşamba', short: 'Çar'),
    (name: 'Perşembe', short: 'Per'),
    (name: 'Cuma', short: 'Cum'),
  ];

  // Öğrenci index -> Gün index -> Ders Listesi
  static const Map<int, Map<int, List<ScheduleItemModel>>> _studentSchedules = {
    // 0: Zeynep Yılmaz (4. Sınıf)
    0: {
      0: [
        ScheduleItemModel(
          id: '101',
          dayIndex: 0,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Türkçe',
          topicTitle: 'Paragrafta Anlam ve Yorum',
          teacherName: 'Fatma Demir',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.completed,
        ),
        ScheduleItemModel(
          id: '102',
          dayIndex: 0,
          startTime: '09:20',
          endTime: '10:00',
          courseName: 'Matematik',
          topicTitle: 'Kesirlerle Toplama ve Çıkarma',
          teacherName: 'Ahmet Yılmaz',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.completed,
        ),
        ScheduleItemModel(
          id: '103',
          dayIndex: 0,
          startTime: '10:10',
          endTime: '10:50',
          courseName: 'Fen Bilimleri',
          topicTitle: 'Kuvvetin Etkileri ve Hareket',
          teacherName: 'Mehmet Kaya',
          classroom: 'Fen Lab.',
          status: ScheduleStatus.upcoming,
        ),
      ],
      1: [
        ScheduleItemModel(
          id: '201',
          dayIndex: 1,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Sosyal Bilgiler',
          topicTitle: 'Kültür ve Mirasımız',
          teacherName: 'Ayşe Çelik',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.completed,
        ),
        ScheduleItemModel(
          id: '202',
          dayIndex: 1,
          startTime: '09:20',
          endTime: '10:00',
          courseName: 'İngilizce',
          topicTitle: 'Unit 4: My Daily Routine',
          teacherName: 'John Smith',
          classroom: 'Dil Lab.',
          status: ScheduleStatus.completed,
        ),
        ScheduleItemModel(
          id: '203',
          dayIndex: 1,
          startTime: '10:10',
          endTime: '10:50',
          courseName: 'Matematik',
          topicTitle: 'Ondalık Kesirler',
          teacherName: 'Ahmet Yılmaz',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
      ],
      2: [
        ScheduleItemModel(
          id: '301',
          dayIndex: 2,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Matematik',
          topicTitle: 'Kesirlerle İşlemler (Ünite 3)',
          teacherName: 'Ahmet Yılmaz',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.completed,
        ),
        ScheduleItemModel(
          id: '302',
          dayIndex: 2,
          startTime: '09:20',
          endTime: '10:00',
          courseName: 'Fen Bilimleri',
          topicTitle: 'Kuvvet ve Mıknatıslar',
          teacherName: 'Mehmet Kaya',
          classroom: 'Fen Lab.',
          status: ScheduleStatus.active,
        ),
        ScheduleItemModel(
          id: '303',
          dayIndex: 2,
          startTime: '10:10',
          endTime: '10:50',
          courseName: 'Türkçe',
          topicTitle: 'Okuma Anlama & Dil Bilgisi',
          teacherName: 'Fatma Demir',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
        ScheduleItemModel(
          id: '304',
          dayIndex: 2,
          startTime: '11:00',
          endTime: '11:40',
          courseName: 'Din Kültürü',
          topicTitle: 'Ahlaki Değerlerimiz',
          teacherName: 'Ali Öztürk',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
      ],
      3: [
        ScheduleItemModel(
          id: '401',
          dayIndex: 3,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Türkçe',
          topicTitle: 'Yazım Kuralları ve Noktalama',
          teacherName: 'Fatma Demir',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
        ScheduleItemModel(
          id: '402',
          dayIndex: 3,
          startTime: '09:20',
          endTime: '10:00',
          courseName: 'Sosyal Bilgiler',
          topicTitle: 'Milli Mücadele Dönemi',
          teacherName: 'Ayşe Çelik',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
      ],
      4: [
        ScheduleItemModel(
          id: '501',
          dayIndex: 4,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Matematik',
          topicTitle: 'Haftalık Konu Tekrarı ve Problem Çözümü',
          teacherName: 'Ahmet Yılmaz',
          classroom: '4-A Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
        ScheduleItemModel(
          id: '502',
          dayIndex: 4,
          startTime: '09:20',
          endTime: '10:00',
          courseName: 'İngilizce',
          topicTitle: 'Listening & Speaking Activity',
          teacherName: 'John Smith',
          classroom: 'Dil Lab.',
          status: ScheduleStatus.upcoming,
        ),
      ],
    },

    // 1: Ahmet Yılmaz (2. Sınıf)
    1: {
      0: [
        ScheduleItemModel(
          id: '601',
          dayIndex: 0,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Hayat Bilgisi',
          topicTitle: 'Okulumuzda Hayat ve Sınıf Kuralları',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.completed,
        ),
        ScheduleItemModel(
          id: '602',
          dayIndex: 0,
          startTime: '09:20',
          endTime: '10:00',
          courseName: 'Türkçe',
          topicTitle: 'Sesli Okuma ve Anlama Etkinliği',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.completed,
        ),
      ],
      1: [
        ScheduleItemModel(
          id: '701',
          dayIndex: 1,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Matematik',
          topicTitle: 'Doğal Sayılarla Basit Toplama',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.completed,
        ),
        ScheduleItemModel(
          id: '702',
          dayIndex: 1,
          startTime: '09:20',
          endTime: '10:00',
          courseName: 'Hayat Bilgisi',
          topicTitle: 'Evimizde Hayat ve Aile İletişimi',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
      ],
      2: [
        ScheduleItemModel(
          id: '801',
          dayIndex: 2,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Hayat Bilgisi',
          topicTitle: 'Okulumuzda Hayat (1. Ünite)',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.active,
        ),
        ScheduleItemModel(
          id: '802',
          dayIndex: 2,
          startTime: '09:20',
          endTime: '10:00',
          courseName: 'Matematik',
          topicTitle: 'Ritmik Saymalar ve Sayı Örüntüleri',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
        ScheduleItemModel(
          id: '803',
          dayIndex: 2,
          startTime: '10:10',
          endTime: '10:50',
          courseName: 'Türkçe',
          topicTitle: 'Görsel Okuma ve Hikaye Tamamlama',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
      ],
      3: [
        ScheduleItemModel(
          id: '901',
          dayIndex: 3,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Türkçe',
          topicTitle: 'Noktalama İşaretleri Çalışması',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
      ],
      4: [
        ScheduleItemModel(
          id: '1001',
          dayIndex: 4,
          startTime: '08:30',
          endTime: '09:10',
          courseName: 'Hayat Bilgisi',
          topicTitle: 'Sağlıklı Hayat ve Temizlik',
          teacherName: 'Canan Arslan',
          classroom: '2-B Sınıfı',
          status: ScheduleStatus.upcoming,
        ),
      ],
    },
  };

  @override
  Widget build(BuildContext context) {
    final studentSchedule = _studentSchedules[_selectedStudentIndex] ?? {};
    final dayItems = studentSchedule[_selectedDayIndex] ?? [];
    final activeItem = dayItems.cast<ScheduleItemModel?>().firstWhere(
          (item) => item?.status == ScheduleStatus.active,
          orElse: () => null,
        );

    final selectedStudent = _students[_selectedStudentIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Başlık alanı ve Öğrenci İsmi
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 20,
                  color: AppColors.secondaryColor,
                ),
                SizedBox(width: 8),
                Text(
                  'Ders Programı',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Öğrenci Seçici (Multi-Student Selector Bar)
        SizedBox(
          height: 58,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _students.length,
            itemBuilder: (context, index) {
              final student = _students[index];
              final isSelected = index == _selectedStudentIndex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedStudentIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 10, top: 2, bottom: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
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
                        radius: 14,
                        backgroundColor: isSelected
                            ? Colors.white
                            : AppColors.secondaryColor.withValues(alpha: 0.1),
                        child: Text(
                          student.avatar,
                          style: TextStyle(
                            fontSize: 12,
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
                            student.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Sora',
                              color: isSelected
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          Text(
                            student.grade,
                            style: TextStyle(
                              fontSize: 10,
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
        const SizedBox(height: 12),

        // Gün Seçici (Day Selector Tabs)
        SizedBox(
          height: 42,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _days.length,
            itemBuilder: (context, index) {
              final day = _days[index];
              final isSelected = index == _selectedDayIndex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDayIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8, bottom: 2, top: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.secondaryColor
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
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
                  child: Center(
                    child: Text(
                      day.short,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),

        // Canlı / Aktif Ders Uyarısı Banner'ı (Varsa)
        if (activeItem != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.approveColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.approveBorderColor,
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.approveBorderColor,
                  offset: Offset(2, 2),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Row(
              children: [
                Image.asset(
                  AppAssets.clockImage,
                  width: 40,
                  height: 40,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ŞU AN DERSTE (${selectedStudent.name.split(' ').first})',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                          letterSpacing: 1.1,
                        ),
                      ),
                      Text(
                        '${activeItem.courseName} - ${activeItem.classroom}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${activeItem.startTime} - ${activeItem.endTime}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Sora',
                      color: AppColors.approveBorderColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Günlük Ders Çizelgesi Akışı
        if (dayItems.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderColor, width: 2),
            ),
            child: const Center(
              child: Text(
                'Bu gün için ders kaydı bulunmuyor.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                  fontFamily: 'Sora',
                ),
              ),
            ),
          )
        else
          ...dayItems.map(
            (item) => ScheduleCardWidget(item: item),
          ),
      ],
    );
  }
}
