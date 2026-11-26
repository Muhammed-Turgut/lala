enum CourseCategory {
  temel,
  sanatSpor,
  secmeli;

  String get key {
    switch (this) {
      case CourseCategory.temel:
        return 'temel';
      case CourseCategory.sanatSpor:
        return 'sanat_spor';
      case CourseCategory.secmeli:
        return 'secmeli';
    }
  }

  String get displayLabel {
    switch (this) {
      case CourseCategory.temel:
        return 'Temel Ders';
      case CourseCategory.sanatSpor:
        return 'Sanat & Spor';
      case CourseCategory.secmeli:
        return 'Seçmeli / Diğer';
    }
  }

  static CourseCategory fromKey(String? raw) {
    switch (raw) {
      case 'sanat_spor':
      case 'sanatSpor':
        return CourseCategory.sanatSpor;
      case 'secmeli':
        return CourseCategory.secmeli;
      default:
        return CourseCategory.temel;
    }
  }
}

class CourseCatalogEntry {
  const CourseCatalogEntry({
    required this.key,
    required this.displayName,
    required this.gradeLevels,
    required this.weeklyHoursByGrade,
    required this.category,
    required this.colorKey,
    this.hasCurriculumTemplate = false,
    this.academicYear = '2025-2026',
  });

  final String key;
  final String displayName;
  final List<int> gradeLevels;
  final Map<int, int> weeklyHoursByGrade;
  final CourseCategory category;
  final String colorKey;
  final bool hasCurriculumTemplate;
  final String academicYear;

  bool isAvailableForGrade(int gradeLevel) => gradeLevels.contains(gradeLevel);

  int? weeklyHoursForGrade(int gradeLevel) => weeklyHoursByGrade[gradeLevel];

  CourseCatalogEntry copyWith({
    String? key,
    String? displayName,
    List<int>? gradeLevels,
    Map<int, int>? weeklyHoursByGrade,
    CourseCategory? category,
    String? colorKey,
    bool? hasCurriculumTemplate,
    String? academicYear,
  }) {
    return CourseCatalogEntry(
      key: key ?? this.key,
      displayName: displayName ?? this.displayName,
      gradeLevels: gradeLevels ?? this.gradeLevels,
      weeklyHoursByGrade: weeklyHoursByGrade ?? this.weeklyHoursByGrade,
      category: category ?? this.category,
      colorKey: colorKey ?? this.colorKey,
      hasCurriculumTemplate:
          hasCurriculumTemplate ?? this.hasCurriculumTemplate,
      academicYear: academicYear ?? this.academicYear,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'key': key,
      'displayName': displayName,
      'gradeLevels': gradeLevels,
      'weeklyHoursByGrade': weeklyHoursByGrade.map(
        (grade, hours) => MapEntry(grade.toString(), hours),
      ),
      'category': category.key,
      'colorKey': colorKey,
      'hasCurriculumTemplate': hasCurriculumTemplate,
      'academicYear': academicYear,
    };
  }

  factory CourseCatalogEntry.fromMap(Map<String, dynamic> map, [String? docId]) {
    final rawHours = map['weeklyHoursByGrade'] as Map?;
    final parsedHours = <int, int>{};
    if (rawHours != null) {
      rawHours.forEach((k, v) {
        final grade = int.tryParse(k.toString());
        final hours = (v as num?)?.toInt();
        if (grade != null && hours != null) {
          parsedHours[grade] = hours;
        }
      });
    }

    return CourseCatalogEntry(
      key: docId ?? (map['key'] as String? ?? ''),
      displayName: map['displayName'] as String? ?? '',
      gradeLevels: (map['gradeLevels'] as List? ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      weeklyHoursByGrade: parsedHours,
      category: CourseCategory.fromKey(map['category'] as String?),
      colorKey: map['colorKey'] as String? ?? 'default',
      hasCurriculumTemplate: map['hasCurriculumTemplate'] as bool? ?? false,
      academicYear: map['academicYear'] as String? ?? '2025-2026',
    );
  }

  /// Normalizes free-text course or branch strings into canonical catalog keys.
  static String normalizeKey(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final lower = raw
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ş', 's')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c')
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .trim();

    if (lower.contains('sinif ogretmen')) return 'sinif_ogretmenligi';
    if (lower.contains('matematik') || lower == 'mat') return 'matematik';
    if (lower.contains('turkce')) return 'turkce';
    if (lower.contains('hayat')) return 'hayat_bilgisi';
    if (lower.contains('fen')) return 'fen_bilimleri';
    if (lower.contains('inkilap') || lower.contains('ataturk')) {
      return 'inkilap_tarihi';
    }
    if (lower.contains('sosyal')) return 'sosyal_bilgiler';
    if (lower.contains('ingilizce') || lower.contains('yabanci dil')) {
      return 'ingilizce';
    }
    if (lower.contains('din kultur') || lower == 'din') return 'din_kulturu';
    if (lower.contains('gorsel') || lower.contains('resim')) {
      return 'gorsel_sanatlar';
    }
    if (lower.contains('muzik')) return 'muzik';
    if (lower.contains('beden') || lower.contains('oyun ve fiziki')) {
      return 'beden_egitimi';
    }
    if (lower.contains('bilisim') || lower.contains('yazilim')) {
      return 'bilisim';
    }
    if (lower.contains('teknoloji ve tasarim')) return 'teknoloji_tasarim';
    if (lower.contains('trafik')) return 'trafik_guvenligi';
    if (lower.contains('insan haklari') || lower.contains('demokrasi')) {
      return 'insan_haklari';
    }
    if (lower.contains('rehberlik') || lower.contains('kariyer')) {
      return 'rehberlik';
    }

    final slug = lower
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return slug.isNotEmpty ? slug : 'custom_ders';
  }
}
