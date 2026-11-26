import 'dart:ui';

class AppColors {
  AppColors._();

  static const Color activeBorderColor = Color(0xFFB32D02);
  static const Color secondaryColor = Color(0xFFFC3E01);
  static const Color scaffoldColor = Color(0xFFFFF9F2);
  static const Color borderColor = Color(0xFFABABAB);
  static const Color inactiveBorder = Color(0xFFE3E3E3);
  static const Color purpleBorderColor = Color(0xFF782ABD);
  static const Color purpleColor = Color(0xFFA241F6);
  static const Color pinkColor = Color(0xFFFF4081);
  static const Color pinkBorderColor = Color(0xFFC2185B);
  static const Color approveColor = Color(0xFF7DD127);
  static const Color approveBorderColor = Color(0xFF6EC119);

  // Course Colors & Borders (Primary & Middle School Subjects)

  /// Mathematics / Matematik
  static const Color mathColor = Color(0xFF1976D2);
  static const Color mathBorderColor = Color(0xFF0D47A1);

  /// Turkish / Türkçe
  static const Color turkishColor = Color(0xFFE53935);
  static const Color turkishBorderColor = Color(0xFFB71C1C);

  /// Science / Fen Bilimleri
  static const Color scienceColor = Color(0xFF8E24AA);
  static const Color scienceBorderColor = Color(0xFF6A1B9A);

  /// Social Studies / Sosyal Bilgiler
  static const Color socialStudiesColor = Color(0xFFFB8C00);
  static const Color socialStudiesBorderColor = Color(0xFFD37602);

  /// Life Science / Hayat Bilgisi
  static const Color lifeScienceColor = Color(0xFF2E7D32);
  static const Color lifeScienceBorderColor = Color(0xFF1B5E20);

  /// English / İngilizce
  static const Color englishColor = Color(0xFF3949AB);
  static const Color englishBorderColor = Color(0xFF1A237E);

  /// Religion & Ethics / Din Kültürü ve Ahlak Bilgisi
  static const Color religionColor = Color(0xFF00897B);
  static const Color religionBorderColor = Color(0xFF004D40);

  /// History & Revolution / T.C. İnkılap Tarihi ve Atatürkçülük
  static const Color historyColor = Color(0xFFD84315);
  static const Color historyBorderColor = Color(0xFFBF360C);

  /// Default fallback course colors
  static const Color defaultCourseColor = Color(0xFFFC3E01);
  static const Color defaultCourseBorderColor = Color(0xFFB32D02);

  /// Returns the main theme color of a course based on its name.
  static Color getCourseColor(String courseName) {
    final name = courseName.toLowerCase();
    if (name.contains('matematik')) return mathColor;
    if (name.contains('türkçe') || name.contains('turkce')) return turkishColor;
    if (name.contains('fen')) return scienceColor;
    if (name.contains('sosyal')) return socialStudiesColor;
    if (name.contains('hayat')) return lifeScienceColor;
    if (name.contains('ingilizce') || name.contains('ing')) return englishColor;
    if (name.contains('din')) return religionColor;
    if (name.contains('inkılap') || name.contains('tarih')) return historyColor;
    return defaultCourseColor;
  }

  /// Returns the border and shadow color of a course based on its name.
  static Color getCourseBorderColor(String courseName) {
    final name = courseName.toLowerCase();
    if (name.contains('matematik')) return mathBorderColor;
    if (name.contains('türkçe') || name.contains('turkce')) {
      return turkishBorderColor;
    }
    if (name.contains('fen')) return scienceBorderColor;
    if (name.contains('sosyal')) return socialStudiesBorderColor;
    if (name.contains('hayat')) return lifeScienceBorderColor;
    if (name.contains('ingilizce') || name.contains('ing')) {
      return englishBorderColor;
    }
    if (name.contains('din')) return religionBorderColor;
    if (name.contains('inkılap') || name.contains('tarih')) {
      return historyBorderColor;
    }
    return defaultCourseBorderColor;
  }

  /// Returns the main theme color of a course based on its canonical colorKey or courseKey.
  static Color getCourseColorByKey(String keyOrName) {
    switch (keyOrName) {
      case 'math':
      case 'matematik':
        return mathColor;
      case 'turkish':
      case 'turkce':
        return turkishColor;
      case 'science':
      case 'fen_bilimleri':
        return scienceColor;
      case 'social':
      case 'sosyal_bilgiler':
      case 'insan_haklari':
        return socialStudiesColor;
      case 'life_science':
      case 'hayat_bilgisi':
      case 'trafik_guvenligi':
        return lifeScienceColor;
      case 'english':
      case 'ingilizce':
      case 'bilisim':
        return englishColor;
      case 'religion':
      case 'din_kulturu':
      case 'rehberlik':
        return religionColor;
      case 'history':
      case 'inkilap_tarihi':
        return historyColor;
      case 'art':
      case 'gorsel_sanatlar':
      case 'teknoloji_tasarim':
        return purpleColor;
      case 'music':
      case 'muzik':
        return pinkColor;
      case 'pe':
      case 'beden_egitimi':
        return approveColor;
      default:
        return getCourseColor(keyOrName);
    }
  }

  /// Returns the border and shadow color of a course based on its canonical colorKey or courseKey.
  static Color getCourseBorderColorByKey(String keyOrName) {
    switch (keyOrName) {
      case 'math':
      case 'matematik':
        return mathBorderColor;
      case 'turkish':
      case 'turkce':
        return turkishBorderColor;
      case 'science':
      case 'fen_bilimleri':
        return scienceBorderColor;
      case 'social':
      case 'sosyal_bilgiler':
      case 'insan_haklari':
        return socialStudiesBorderColor;
      case 'life_science':
      case 'hayat_bilgisi':
      case 'trafik_guvenligi':
        return lifeScienceBorderColor;
      case 'english':
      case 'ingilizce':
      case 'bilisim':
        return englishBorderColor;
      case 'religion':
      case 'din_kulturu':
      case 'rehberlik':
        return religionBorderColor;
      case 'history':
      case 'inkilap_tarihi':
        return historyBorderColor;
      case 'art':
      case 'gorsel_sanatlar':
      case 'teknoloji_tasarim':
        return purpleBorderColor;
      case 'music':
      case 'muzik':
        return pinkBorderColor;
      case 'pe':
      case 'beden_egitimi':
        return approveBorderColor;
      default:
        return getCourseBorderColor(keyOrName);
    }
  }
}
