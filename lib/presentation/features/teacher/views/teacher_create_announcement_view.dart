import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lala/core/constants/app_colors.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/presentation/view_models/class_view_model.dart';
import 'package:lala/presentation/view_models/teacher_profile_view_model.dart';
import 'package:lala/presentation/widgets/common/common_message_bar.dart';
import 'package:lala/presentation/widgets/common/custom_back_button.dart';
import 'package:lala/presentation/widgets/common/custom_button.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';
import 'package:provider/provider.dart';

class AnnouncementTemplate {
  final String label;
  final Color color;
  final String defaultTitle;
  final String defaultContent;
  final String category;

  const AnnouncementTemplate({
    required this.label,
    required this.color,
    required this.defaultTitle,
    required this.defaultContent,
    required this.category,
  });
}

class TeacherCreateAnnouncementView extends StatefulWidget {
  const TeacherCreateAnnouncementView({this.existingFeed, super.key});

  final ClassFeedModel? existingFeed;

  @override
  State<TeacherCreateAnnouncementView> createState() =>
      _TeacherCreateAnnouncementViewState();
}

class _TeacherCreateAnnouncementViewState
    extends State<TeacherCreateAnnouncementView> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _eventDateController = TextEditingController();
  bool _isLoading = false;
  int? _selectedTemplateIndex;

  static const List<AnnouncementTemplate> _templates = [
    AnnouncementTemplate(
      label: 'Sınavlar',
      color: AppColors.mathColor,
      defaultTitle: '1. Dönem 2. Yazılı Sınav Sonuçları Açıklandı',
      defaultContent:
          'Değerli velilerimiz, öğrencilerimizin 1. dönem 2. yazılı sınav sonuçları açıklanmıştır. Sınav notlarını ve detaylı değerlendirmeyi uygulama üzerinden inceleyebilirsiniz.',
      category: 'Sınavlar',
    ),
    AnnouncementTemplate(
      label: 'Veli Toplantısı',
      color: AppColors.purpleColor,
      defaultTitle: '1. Dönem Genel Veli Bilgilendirme Toplantısı',
      defaultContent:
          'Sayın velilerimiz, öğrencilerimizin akademik gelişimi ve okul içi davranışlarını değerlendirmek üzere Cuma günü saat 15:30\'da sınıfımızda veli toplantısı yapılacaktır. Katılımınız önemle rica olunur.',
      category: 'Veli Toplantısı',
    ),
    AnnouncementTemplate(
      label: 'Okul Gezisi',
      color: AppColors.socialStudiesColor,
      defaultTitle: 'Bilim Müzesi Gezisi ve Veli İzin Formları',
      defaultContent:
          'Sevgili velilerimiz, sınıfımızla düzenleyeceğimiz Bilim Müzesi gezisi için hazırlanan veli izin belgelerini en geç Cuma gününe kadar doldurup teslim etmenizi rica ederiz.',
      category: 'Okul Gezisi',
    ),
    AnnouncementTemplate(
      label: 'Önemli Tarih',
      color: AppColors.turkishColor,
      defaultTitle: 'Ara Tatil ve Önemli Tarih Hatırlatması',
      defaultContent:
          'Değerli velilerimiz, önümüzdeki hafta başlayacak olan ara tatil sürecinde öğrencilerimizin bol kitap okumalarını ve dinlenmelerini tavsiye ederiz. Okul açılış tarihimiz panoda yayınlanmıştır.',
      category: 'Önemli Tarih',
    ),
    AnnouncementTemplate(
      label: 'Özel Duyuru',
      color: AppColors.secondaryColor,
      defaultTitle: '',
      defaultContent: '',
      category: 'Genel',
    ),
  ];

  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    if (widget.existingFeed != null) {
      _titleController.text = widget.existingFeed!.title;
      _contentController.text = widget.existingFeed!.content;
    }
    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTextChanged);
    _contentController.removeListener(_onTextChanged);
    _titleController.dispose();
    _contentController.dispose();
    _eventDateController.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _titleController.text.trim().isNotEmpty &&
      _contentController.text.trim().isNotEmpty;

  void _applyTemplate(int index) {
    final tpl = _templates[index];
    setState(() {
      _selectedTemplateIndex = index;
      _titleController.text = tpl.defaultTitle;
      _contentController.text = tpl.defaultContent;
    });
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.purpleColor,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) return;
    if (!mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime ?? now),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.purpleColor,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    final finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime?.hour ?? 9,
      pickedTime?.minute ?? 0,
    );

    setState(() {
      _selectedDateTime = finalDateTime;
      final dayStr = finalDateTime.day.toString().padLeft(2, '0');
      final monthStr = finalDateTime.month.toString().padLeft(2, '0');
      final yearStr = finalDateTime.year.toString();
      final hourStr = finalDateTime.hour.toString().padLeft(2, '0');
      final minStr = finalDateTime.minute.toString().padLeft(2, '0');

      _eventDateController.text =
          '$dayStr.$monthStr.$yearStr · Saat: $hourStr:$minStr';
    });
  }

  Future<void> _delete() async {
    if (widget.existingFeed == null || _isLoading) return;

    final classId = context.read<ClassViewModel>().state.selectedClassId;
    if (classId == null || classId.isEmpty) return;

    setState(() => _isLoading = true);

    final success = await context.read<ClassViewModel>().deleteFeed(
          classId: classId,
          feedId: widget.existingFeed!.id,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      CommonMessageBar.showError(context, 'Duyuru başarıyla silindi.');
      if (context.canPop()) {
        context.pop();
      } else {
        Navigator.of(context).pop();
      }
    } else {
      CommonMessageBar.showError(
        context,
        'Duyuru silinirken hata oluştu. Lütfen tekrar deneyin.',
      );
    }
  }

  Future<void> _submit() async {
    if (!_isValid || _isLoading) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      CommonMessageBar.showError(context, 'Oturum açmış öğretmen bulunamadı.');
      return;
    }

    final teacher = context.read<TeacherProfileViewModel>().state.teacher;
    final teacherName = teacher?.fullName.isNotEmpty == true
        ? teacher!.fullName
        : (user.displayName ?? 'Öğretmen');
    final teacherBranch = teacher?.subject ?? teacher?.title ?? 'Sınıf Öğretmeni';

    final classId = context.read<ClassViewModel>().state.selectedClassId;

    if (classId == null || classId.isEmpty) {
      CommonMessageBar.showError(
        context,
        'Lütfen öncelikle duyuru yayınlamak istediğiniz sınıfı seçin.',
      );
      return;
    }

    setState(() => _isLoading = true);

    final success = await context.read<ClassViewModel>().addFeed(
          classId: classId,
          title: title,
          content: content,
          teacherName: teacherName,
          teacherBranch: teacherBranch,
          teacherUid: user.uid,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      CommonMessageBar.showError(
        context,
        widget.existingFeed != null
            ? 'Duyuru başarıyla güncellendi.'
            : 'Yeni duyuru başarıyla yayınlandı.',
      );
      if (context.canPop()) {
        context.pop();
      } else {
        Navigator.of(context).pop();
      }
    } else {
      CommonMessageBar.showError(
        context,
        'İşlem gerçekleştirilirken hata oluştu. Lütfen tekrar deneyin.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final classVm = context.watch<ClassViewModel>();
    final classes = classVm.state.classes;
    final selectedClassId = classVm.state.selectedClassId;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar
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
                  Text(
                    widget.existingFeed != null
                        ? 'Duyuruyu İncele / Düzenle'
                        : 'Yeni Duyuru Yayınla',
                    style: const TextStyle(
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
                    // Target Class Selector (Sınıf Seçimi)
                    if (classes.isNotEmpty) ...[
                      const Text(
                        'Hedef Sınıf Seçimi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Sora',
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: classes.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cls = classes[index];
                            final isSelected = cls.id == selectedClassId;
                            return GestureDetector(
                              onTap: () {
                                context.read<ClassViewModel>().selectClass(cls.id);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.purpleColor
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.purpleColor
                                        : AppColors.borderColor,
                                    width: 2,
                                  ),
                                ),
                                child: Text(
                                  cls.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Hazır Duyuru Şablonları Bölümü
                    const Text(
                      'Hızlı Duyuru Şablonları',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Sora',
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Bir şablon seçerek metinleri otomatik doldurabilirsiniz:',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Sora',
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        clipBehavior: Clip.none,
                        padding: const EdgeInsets.only(left: 2, right: 8, top: 2, bottom: 6),
                        scrollDirection: Axis.horizontal,
                        itemCount: _templates.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final isSelected = _selectedTemplateIndex == index;
                          final tpl = _templates[index];
                          return GestureDetector(
                            onTap: () => _applyTemplate(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? tpl.color : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? tpl.color
                                      : AppColors.borderColor,
                                  width: isSelected ? 2.5 : 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isSelected
                                        ? tpl.color
                                        : AppColors.borderColor,
                                    offset: const Offset(2, 2),
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  tpl.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Sora',
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Duyuru Form Kartı
                    Container(
                      padding: const EdgeInsets.all(18),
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.campaign_rounded,
                                color: AppColors.purpleColor,
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Duyuru Detayları',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          CustomTextField(
                            controller: _titleController,
                            labelText: 'Duyuru Başlığı',
                            hintText:
                                'Örn: 1. Dönem 2. Yazılı Sınav Sonuçları Açıklandı',
                          ),
                          const SizedBox(height: 14),

                          CustomTextField(
                            controller: _contentController,
                            labelText: 'Duyuru İçeriği ve Açıklama',
                            hintText:
                                'Velilerinizin göreceği duyuru detaylarını buraya yazabilirsiniz...',
                            maxLines: 5,
                          ),
                          const SizedBox(height: 14),

                          GestureDetector(
                            onTap: _pickDateTime,
                            child: AbsorbPointer(
                              child: CustomTextField(
                                controller: _eventDateController,
                                labelText: 'Etkinlik / Önemli Tarih Seçin (Opsiyonel)',
                                hintText: 'Takvimden Tarih ve Saat Seçiniz',
                                suffixIcon: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.purpleColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Actions Area (Düzenleme modunda Sil & Kaydet butonları)
                    if (widget.existingFeed != null)
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              borderRadius: 16,
                              borderColor: AppColors.turkishBorderColor,
                              borderWidth: 2,
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.turkishColor,
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.turkishBorderColor,
                                  offset: Offset(3, 3),
                                  blurRadius: 0,
                                ),
                              ],
                              isLoading: _isLoading,
                              onPressButton: _isLoading ? null : _delete,
                              child: const Text(
                                'Duyuruyu Sil',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomButton(
                              borderRadius: 16,
                              borderColor: _isValid
                                  ? AppColors.purpleBorderColor
                                  : AppColors.borderColor,
                              borderWidth: 2,
                              backgroundColor:
                                  _isValid ? AppColors.purpleColor : Colors.grey[300],
                              boxShadow: [
                                BoxShadow(
                                  color: _isValid
                                      ? AppColors.purpleBorderColor
                                      : Colors.grey[400]!,
                                  offset: const Offset(3, 3),
                                  blurRadius: 0,
                                ),
                              ],
                              isLoading: _isLoading,
                              onPressButton: _isValid && !_isLoading ? _submit : null,
                              child: Text(
                                'Değişiklikleri Kaydet',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Sora',
                                  color: _isValid ? Colors.white : Colors.grey[600],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      CustomButton(
                        borderRadius: 16,
                        borderColor: _isValid
                            ? AppColors.purpleBorderColor
                            : AppColors.borderColor,
                        borderWidth: 2,
                        backgroundColor:
                            _isValid ? AppColors.purpleColor : Colors.grey[300],
                        boxShadow: [
                          BoxShadow(
                            color: _isValid
                                ? AppColors.purpleBorderColor
                                : Colors.grey[400]!,
                            offset: const Offset(3, 3),
                            blurRadius: 0,
                          ),
                        ],
                        isLoading: _isLoading,
                        onPressButton: _isValid && !_isLoading ? _submit : null,
                        child: Text(
                          'Duyuruyu Yayınla',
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
          ],
        ),
      ),
    );
  }
}
