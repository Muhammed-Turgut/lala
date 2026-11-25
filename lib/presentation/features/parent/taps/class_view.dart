import 'package:flutter/material.dart';
import 'package:lala/core/constants/app_assets.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/student_selector_widget.dart';
import 'package:lala/presentation/widgets/dialogs/join_class_dialog.dart';
import 'package:lala/presentation/widgets/home/instagram_gallery_post_card.dart';
import 'package:provider/provider.dart';

class ParentClassView extends StatefulWidget {
  const ParentClassView({super.key});

  @override
  State<ParentClassView> createState() => _ParentClassViewState();
}

class _ParentClassViewState extends State<ParentClassView> {
  int _selectedStudentIndex = 0;

  static const List<StudentSelectorItem> _students = [
    (name: 'Zeynep Yılmaz', grade: '4. Sınıf A Şubesi', avatar: 'Z'),
    (name: 'Ahmet Yılmaz', grade: '2. Sınıf B Şubesi', avatar: 'A'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClassForCurrentStudent();
    });
  }

  void _loadClassForCurrentStudent() {
    final classId = _selectedStudentIndex == 0 ? '4-A' : '2-B';
    context.read<ClassViewModel>().selectClass(classId);
  }

  static const Map<int, List<(String name, String branch, String meetingHours)>>
  _studentTeachers = {
    0: [
      ('Canan Arslan', 'Sınıf Öğretmeni', 'Salı 14:00 - 15:00'),
      ('Ahmet Yılmaz', 'Matematik Öğretmeni', 'Çarşamba 11:00 - 12:00'),
      ('Fatma Demir', 'Türkçe Öğretmeni', 'Perşembe 13:30 - 14:30'),
      ('Mehmet Kaya', 'Fen Bilimleri Öğretmeni', 'Cuma 10:00 - 11:00'),
    ],
    1: [
      ('Canan Arslan', 'Sınıf Öğretmeni', 'Salı 14:00 - 15:00'),
      ('John Smith', 'İngilizce Öğretmeni', 'Pazartesi 15:00 - 16:00'),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final student = _students[_selectedStudentIndex];
    final classVm = context.watch<ClassViewModel>();
    final homeworks = classVm.state.homeworks;
    final feeds = classVm.state.feeds;
    final teachers = _studentTeachers[_selectedStudentIndex] ?? [];

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Öğrenci Seçici (Multi-Child Selector Bar)

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Öğrenci Seçimi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    CustomButton(
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      borderRadius: 14,
                      borderColor: AppColors.secondaryColor,
                      borderWidth: 2,
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.secondaryColor,
                      vertical: 4,
                      horizontal: 10,
                      onPressButton: () async {
                        final joined = await JoinClassDialog.show(context);
                        if (joined == true && mounted) {
                          _loadClassForCurrentStudent();
                        }
                      },
                      child: const Row(
                        children: [
                          Icon(Icons.vpn_key_rounded, size: 14, color: AppColors.secondaryColor),
                          SizedBox(width: 4),
                          Text(
                            'Davet Kodu Gir',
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
                  ],
                ),
              ),
              StudentSelectorWidget(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                students: _students,
                selectedIndex: _selectedStudentIndex,
                onStudentSelected: (index) {
                  setState(() {
                    _selectedStudentIndex = index;
                  });
                  _loadClassForCurrentStudent();
                },
              ),
              const SizedBox(height: 16),

              // Karatahta Ödev Panosu (_buildClassBlackBoard)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildClassBlackBoard(
                  studentName: student.name,
                  gradeName: student.grade.split(' ').take(2).join(' '),
                  homeworks: homeworks,
                ),
              ),
              const SizedBox(height: 24),

              // Sınıf Duyuruları Akışı (Class Feed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sınıf Duyuruları & Ödev Akışı',
                          style: TextStyle(
                            fontSize: 18,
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
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...feeds.map((feed) => _buildFeedItem(feed)),
                    const SizedBox(height: 24),

                    // Sınıf Fotoğraf Galerisi (Instagram Gönderileri)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          '${classVm.state.gallery.length} Gönderi',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (classVm.state.gallery.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderColor, width: 2),
                        ),
                        child: const Center(
                          child: Text(
                            'Bu sınıf için henüz fotoğraf paylaşılmadı.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                              fontFamily: 'Sora',
                            ),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 380,
                        child: ListView.separated(
                          clipBehavior: Clip.none,
                          scrollDirection: Axis.horizontal,
                          itemCount: classVm.state.gallery.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final item = classVm.state.gallery[index];
                            return SizedBox(
                              width: 320,
                              child: InstagramGalleryPostCard(item: item),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Sınıf Öğretmenleri Kadrosu
                    const Text(
                      'Sınıf ve Branş Öğretmenleri',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...teachers.map(
                      (t) => _buildTeacherCard(
                        name: t.$1,
                        branch: t.$2,
                        meetingHours: t.$3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassBlackBoard({
    required String studentName,
    required String gradeName,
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
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tahta Üst Başlık (Tebeşir Sarısı & Beyazı)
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
                        gradeName.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Color(0xFFFFF59D),
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        studentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Sora',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white30, height: 12),

                // Tebeşir Başlığı
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'GÜNÜN ÖDEVLERİ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.white,
                        //Color(0xFFFFF59D),
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Tebeşir Ödev Maddeleri (Maksimum 2 Ödev)
                if (displayedHomeworks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Text(
                        'Bugün için ödev bulunmuyor!',
                        style: TextStyle(
                          fontSize: 13,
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
                          Text(
                            hw.isCompleted ? '✓ ' : '• ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: hw.isCompleted
                                  ? AppColors.approveColor
                                  : const Color(0xFFFFF59D),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hw.courseName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: hw.isCompleted
                                        ? Colors.white60
                                        : const Color(0xFFFFFDE7),
                                    decoration: hw.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    decorationColor: Colors.white60,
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
                                    color: hw.isCompleted
                                        ? Colors.white38
                                        : Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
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
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                // Tüm Ödevleri Gör Butonu (CustomButton - rules.md)
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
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
                      child: const Text(
                        'Tüm Ödevleri Gör',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontFamily: 'Sora',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressButton: () {},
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

  Widget _buildFeedItem(ClassFeedModel feed) {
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
                    style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                  ),
                ],
              ),
              Text(
                feed.date,
                style: TextStyle(
                  fontSize: 11,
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
              color: Colors.black87,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${feed.commentCount} Yanıt / Soru',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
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
                child: const Text(
                  'İncele / Soru Sor',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontFamily: 'Sora',
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onPressButton: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherCard({
    required String name,
    required String branch,
    required String meetingHours,
  }) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Sora',
                  ),
                ),
                Text(
                  branch,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Görüşme: $meetingHours',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          CustomButton(
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            borderRadius: 16,
            borderColor: AppColors.activeBorderColor,
            borderWidth: 2,
            backgroundColor: AppColors.secondaryColor,
            vertical: 4,
            child: const Text(
              'Mesaj Gönder',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontFamily: 'Sora',
                fontWeight: FontWeight.w800,
              ),
            ),
            onPressButton: () {},
          ),
        ],
      ),
    );
  }
}
