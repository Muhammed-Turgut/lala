import 'package:lala/core/models/course_catalog_entry.dart';

class CurriculumTemplateUnit {
  const CurriculumTemplateUnit({
    required this.title,
    this.description,
    this.isChestUnit = false,
  });

  final String title;
  final String? description;
  final bool isChestUnit;

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'isChestUnit': isChestUnit,
      };

  factory CurriculumTemplateUnit.fromMap(Map<String, dynamic> map) {
    return CurriculumTemplateUnit(
      title: map['title'] as String? ?? '',
      description: map['description'] as String?,
      isChestUnit: map['isChestUnit'] as bool? ?? false,
    );
  }
}

/// MEB Talim ve Terbiye Kurulu Başkanlığı (TTKB) 2025-2026 Haftalık Ders Çizelgesi
/// ve Türkiye Yüzyılı Maarif Modeli baz alınarak hazırlanmış ders ve ünite veri seti.
class MebCurriculumData {
  MebCurriculumData._();

  static const String currentAcademicYear = '2025-2026';
  static const int catalogVersion = 1;

  /// Öğretmen profilinde ve sınıf katılımında kullanılan sabit branş seçenekleri.
  static const List<({String key, String label})> teacherBranches = [
    (key: 'sinif_ogretmenligi', label: 'Sınıf Öğretmenliği'),
    (key: 'turkce', label: 'Türkçe'),
    (key: 'matematik', label: 'Matematik'),
    (key: 'fen_bilimleri', label: 'Fen Bilimleri'),
    (key: 'sosyal_bilgiler', label: 'Sosyal Bilgiler'),
    (key: 'ingilizce', label: 'İngilizce'),
    (key: 'hayat_bilgisi', label: 'Hayat Bilgisi'),
    (key: 'din_kulturu', label: 'Din Kültürü ve Ahlak Bilgisi'),
    (key: 'inkilap_tarihi', label: 'T.C. İnkılap Tarihi ve Atatürkçülük'),
    (key: 'gorsel_sanatlar', label: 'Görsel Sanatlar'),
    (key: 'muzik', label: 'Müzik'),
    (key: 'beden_egitimi', label: 'Beden Eğitimi ve Spor'),
    (key: 'bilisim', label: 'Bilişim Teknolojileri ve Yazılım'),
    (key: 'teknoloji_tasarim', label: 'Teknoloji ve Tasarım'),
    (key: 'rehberlik', label: 'Rehberlik ve Kariyer Planlama'),
  ];

  static String branchLabelForKey(String? key) {
    if (key == null || key.isEmpty) return 'Sınıf Öğretmenliği';
    for (final b in teacherBranches) {
      if (b.key == key) return b.label;
    }
    for (final c in defaultCatalog) {
      if (c.key == key) return c.displayName;
    }
    return key;
  }

  /// MEB İlkokul (1-4) ve Ortaokul (5-8) Zorunlu Haftalık Ders Çizelgesi Kataloğu.
  static const List<CourseCatalogEntry> defaultCatalog = [
    CourseCatalogEntry(
      key: 'turkce',
      displayName: 'Türkçe',
      gradeLevels: [1, 2, 3, 4, 5, 6, 7, 8],
      weeklyHoursByGrade: {
        1: 10,
        2: 10,
        3: 8,
        4: 8,
        5: 6,
        6: 6,
        7: 5,
        8: 5,
      },
      category: CourseCategory.temel,
      colorKey: 'turkish',
      hasCurriculumTemplate: true,
    ),
    CourseCatalogEntry(
      key: 'matematik',
      displayName: 'Matematik',
      gradeLevels: [1, 2, 3, 4, 5, 6, 7, 8],
      weeklyHoursByGrade: {
        1: 5,
        2: 5,
        3: 5,
        4: 5,
        5: 5,
        6: 5,
        7: 5,
        8: 5,
      },
      category: CourseCategory.temel,
      colorKey: 'math',
      hasCurriculumTemplate: true,
    ),
    CourseCatalogEntry(
      key: 'hayat_bilgisi',
      displayName: 'Hayat Bilgisi',
      gradeLevels: [1, 2, 3],
      weeklyHoursByGrade: {1: 4, 2: 4, 3: 3},
      category: CourseCategory.temel,
      colorKey: 'life_science',
      hasCurriculumTemplate: true,
    ),
    CourseCatalogEntry(
      key: 'fen_bilimleri',
      displayName: 'Fen Bilimleri',
      gradeLevels: [3, 4, 5, 6, 7, 8],
      weeklyHoursByGrade: {3: 3, 4: 3, 5: 4, 6: 4, 7: 4, 8: 4},
      category: CourseCategory.temel,
      colorKey: 'science',
      hasCurriculumTemplate: true,
    ),
    CourseCatalogEntry(
      key: 'sosyal_bilgiler',
      displayName: 'Sosyal Bilgiler',
      gradeLevels: [4, 5, 6, 7],
      weeklyHoursByGrade: {4: 3, 5: 3, 6: 3, 7: 3},
      category: CourseCategory.temel,
      colorKey: 'social',
      hasCurriculumTemplate: true,
    ),
    CourseCatalogEntry(
      key: 'inkilap_tarihi',
      displayName: 'T.C. İnkılap Tarihi ve Atatürkçülük',
      gradeLevels: [8],
      weeklyHoursByGrade: {8: 2},
      category: CourseCategory.temel,
      colorKey: 'history',
      hasCurriculumTemplate: true,
    ),
    CourseCatalogEntry(
      key: 'ingilizce',
      displayName: 'İngilizce',
      gradeLevels: [2, 3, 4, 5, 6, 7, 8],
      weeklyHoursByGrade: {2: 2, 3: 2, 4: 2, 5: 3, 6: 3, 7: 4, 8: 4},
      category: CourseCategory.temel,
      colorKey: 'english',
      hasCurriculumTemplate: true,
    ),
    CourseCatalogEntry(
      key: 'din_kulturu',
      displayName: 'Din Kültürü ve Ahlak Bilgisi',
      gradeLevels: [4, 5, 6, 7, 8],
      weeklyHoursByGrade: {4: 2, 5: 2, 6: 2, 7: 2, 8: 2},
      category: CourseCategory.temel,
      colorKey: 'religion',
      hasCurriculumTemplate: true,
    ),
    CourseCatalogEntry(
      key: 'gorsel_sanatlar',
      displayName: 'Görsel Sanatlar',
      gradeLevels: [1, 2, 3, 4, 5, 6, 7, 8],
      weeklyHoursByGrade: {1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 1},
      category: CourseCategory.sanatSpor,
      colorKey: 'art',
      hasCurriculumTemplate: false,
    ),
    CourseCatalogEntry(
      key: 'muzik',
      displayName: 'Müzik',
      gradeLevels: [1, 2, 3, 4, 5, 6, 7, 8],
      weeklyHoursByGrade: {1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 1},
      category: CourseCategory.sanatSpor,
      colorKey: 'music',
      hasCurriculumTemplate: false,
    ),
    CourseCatalogEntry(
      key: 'beden_egitimi',
      displayName: 'Beden Eğitimi ve Oyun / Spor',
      gradeLevels: [1, 2, 3, 4, 5, 6, 7, 8],
      weeklyHoursByGrade: {1: 5, 2: 5, 3: 5, 4: 2, 5: 2, 6: 2, 7: 2, 8: 2},
      category: CourseCategory.sanatSpor,
      colorKey: 'pe',
      hasCurriculumTemplate: false,
    ),
    CourseCatalogEntry(
      key: 'insan_haklari',
      displayName: 'İnsan Hakları, Yurttaşlık ve Demokrasi',
      gradeLevels: [4],
      weeklyHoursByGrade: {4: 2},
      category: CourseCategory.temel,
      colorKey: 'social',
      hasCurriculumTemplate: false,
    ),
    CourseCatalogEntry(
      key: 'trafik_guvenligi',
      displayName: 'Trafik Güvenliği',
      gradeLevels: [4],
      weeklyHoursByGrade: {4: 1},
      category: CourseCategory.temel,
      colorKey: 'life_science',
      hasCurriculumTemplate: false,
    ),
    CourseCatalogEntry(
      key: 'bilisim',
      displayName: 'Bilişim Teknolojileri ve Yazılım',
      gradeLevels: [5, 6],
      weeklyHoursByGrade: {5: 2, 6: 2},
      category: CourseCategory.secmeli,
      colorKey: 'english',
      hasCurriculumTemplate: false,
    ),
    CourseCatalogEntry(
      key: 'teknoloji_tasarim',
      displayName: 'Teknoloji ve Tasarım',
      gradeLevels: [7, 8],
      weeklyHoursByGrade: {7: 2, 8: 2},
      category: CourseCategory.secmeli,
      colorKey: 'art',
      hasCurriculumTemplate: false,
    ),
    CourseCatalogEntry(
      key: 'rehberlik',
      displayName: 'Rehberlik ve Kariyer Planlama',
      gradeLevels: [5, 6, 7, 8],
      weeklyHoursByGrade: {5: 1, 6: 1, 7: 1, 8: 1},
      category: CourseCategory.secmeli,
      colorKey: 'religion',
      hasCurriculumTemplate: false,
    ),
  ];

  static List<CourseCatalogEntry> coursesForGrade(int gradeLevel) {
    return defaultCatalog
        .where((c) => c.isAvailableForGrade(gradeLevel))
        .toList();
  }

  static CourseCatalogEntry? findByKey(String courseKey) {
    for (final entry in defaultCatalog) {
      if (entry.key == courseKey) return entry;
    }
    return null;
  }

  /// Sınıf seviyesi ve ders anahtarına göre MEB ünite / tema şablonunu döndürür.
  static List<CurriculumTemplateUnit> getTemplateUnits({
    required int gradeLevel,
    required String courseKey,
  }) {
    final rawTitles = _rawTemplateMap['${gradeLevel}_$courseKey'] ??
        _fallbackTemplatesByCourse[courseKey] ??
        const [];
    if (rawTitles.isEmpty) return const [];

    final result = <CurriculumTemplateUnit>[];
    for (var i = 0; i < rawTitles.length; i++) {
      final item = rawTitles[i];
      result.add(
        CurriculumTemplateUnit(
          title: item.$1,
          description: item.$2,
        ),
      );
      // Her 3 ünitede bir veya dönem ortasında Duolingo tarzı kontrol sandığı ekle
      if ((i + 1) % 3 == 0 && i < rawTitles.length - 1) {
        final stage = (i + 1) ~/ 3;
        result.add(
          CurriculumTemplateUnit(
            title: '$stage. Bölüm Değerlendirme Sandığı',
            description: 'Önceki ünitelerin genel tekrarı ve kazanım kontrol noktası.',
            isChestUnit: true,
          ),
        );
      }
    }
    result.add(
      const CurriculumTemplateUnit(
        title: 'Yıl Sonu Başarı Sandığı',
        description: 'Tüm müfredat kazanımları başarıyla tamamlandı!',
        isChestUnit: true,
      ),
    );
    return result;
  }

  static const Map<String, List<(String, String)>> _rawTemplateMap = {
    // ==================== TÜRKÇE (1-8) ====================
    '1_turkce': [
      ('Güzel Davranışlarımız (ANETİL Ses Grubu)', 'İlk okuma yazmaya hazırlık ve temel sesler'),
      ('Mustafa Kemal’den Atatürk’e (OKURİM Ses Grubu)', 'Hece ve kelime oluşturma çalışmaları'),
      ('Çevremizdeki Yaşam (ÜSÖYDZ Ses Grubu)', 'Kısa metin okuma ve yazma etkinlikleri'),
      ('Hayal Gücümüz (ÇBŞCĞP Ses Grubu)', 'Tüm harflerle akıcı okuma ve anlama'),
      ('Doğa ve İnsan (HVFJ Ses Grubu & Metinler)', 'Serbest okuma ve sözlü iletişim becerileri'),
      ('Sanat ve Bilim Dünyası', 'Şiir, hikâye okuma ve anlamlandırma'),
    ],
    '2_turkce': [
      ('Erdemler ve Değerlerimiz', 'Harf, hece bilgisi ve sözcükte anlam'),
      ('Millî Mücadele ve Atatürk', 'Metin anlama ve ana duygu kavrama'),
      ('Doğa ve Evren', 'Eş ve zıt anlamlı kelimeler, cümle bilgisi'),
      ('Oyun ve Çocuk Dünyası', 'Hikâye unsurları (olay, yer, zaman, şahıs)'),
      ('Sağlıklı Yaşam ve Spor', 'Yazım kuralları ve noktalama işaretleri'),
      ('Bilim ve Keşifler', 'Bilgilendirici metinler ve görsel okuma'),
    ],
    '3_turkce': [
      ('Birey ve Toplum', 'Sözcükte anlam, eş sesli ve zıt anlamlı kelimeler'),
      ('Millî Kültürümüz ve Atatürk', 'Şiir bilgisi, ana duygu ve tema'),
      ('Okuma Kültürü', 'Cümlede anlam, sebep-sonuç ve karşılaştırma'),
      ('Doğa ve Çevremiz', 'Paragrafta konu ve ana düşünce'),
      ('Bilim ve Teknoloji', 'Yazım kuralları ve noktalama işaretleri'),
      ('Vatandaşlık ve Haklarımız', 'Metin türleri ve öyküleyici yazma'),
    ],
    '4_turkce': [
      ('Erdemler (Sözcükte Anlam)', 'Gerçek, mecaz ve terim anlamlı sözcükler'),
      ('Millî Mücadele ve Atatürk (Cümlede Anlam)', 'Öznel-nesnel yargılar, neden-sonuç cümleleri'),
      ('Doğa ve İnsan (Paragrafta Anlam)', 'Paragrafın konusu, başlığı ve ana düşüncesi'),
      ('Kültür ve Miras (Metin Türleri)', 'Hikâye, fabl, masal ve bilgilendirici metinler'),
      ('Bilim ve Teknoloji (Yazım Kuralları)', 'Büyük harfler, de/ki ve mi eklerinin yazımı'),
      ('Sanat ve İletişim (Noktalama İşaretleri)', 'Nokta, virgül, iki nokta, tırnak işareti'),
    ],
    '5_turkce': [
      ('Oyun Dünyası', 'Çok anlamlılık, deyimler ve atasözleri'),
      ('Atatürk’ü Tanımak', 'Metinde ana düşünce ve yardımcı düşünceler'),
      ('Duygularımı Tanıyorum', 'Kökler, yapım ve çekim ekleri'),
      ('Geleneklerimiz ve Kültürümüz', 'Hikâye edici ve bilgilendirici metin analizi'),
      ('İletişim ve Sosyal İlişkiler', 'Ses olayları ve yazım kuralları'),
      ('Sağlıklı Yaşıyorum ve Doğa', 'Noktalama işaretleri ve görsel yorumlama'),
    ],
    '6_turkce': [
      ('Dilimizin Zenginliği', 'Sözcükte ve söz öbeklerinde anlam'),
      ('Bağımsızlık Yolu', 'İsimler, sıfatlar, zamirler ve tamlamalar'),
      ('Farklı Dünyalar ve Çocuk', 'Paragrafta yapı ve anlatım biçimleri'),
      ('İletişim ve Empati', 'Edat, bağlaç ve ünlemler'),
      ('Bilim ve Araştırma', 'Metin karşılaştırma ve sözel mantık'),
      ('Doğa ve Evren', 'Yazım kuralları ve noktalama uygulamaları'),
    ],
    '7_turkce': [
      ('İletişim ve Kişisel Gelişim', 'Fiillerde anlam (iş, oluş, durum) ve kip ekleri'),
      ('Millî Mücadele ve Atatürk', 'Fiillerde yapı (basit, türemiş, birleşik)'),
      ('Toplum Hayatı ve Kültür', 'Zarflar (belirteçler) ve cümleye kattığı anlamlar'),
      ('Bilim ve Keşifler', 'Paragrafta düşünceyi geliştirme yolları'),
      ('Doğa ve Çevre Bilinci', 'Ek fiil ve anlatım bozuklukları'),
      ('Sanat, Üretim ve Tüketim', 'Metin türleri, söz sanatları ve görsel okuma'),
    ],
    '8_turkce': [
      ('Fiilimsiler ve Sözcükte Anlam', 'İsim-fiil, sıfat-fiil, zarf-fiil ve çok anlamlılık'),
      ('Cümlenin Ögeleri ve Cümlede Anlam', 'Temel ve yardımcı ögeler, anlam ilişkileri'),
      ('Fiilde Çatı ve Paragraf Yorumu', 'Özne-yüklem ve nesne-yüklem ilişkisi, paragraf yapısı'),
      ('Cümle Türleri ve Sözel Mantık', 'Yapısına ve anlamına göre cümleler, muhakeme'),
      ('Yazım Kuralları ve Noktalama İşaretleri', 'LGS odaklı yazım ve noktalama uygulamaları'),
      ('Metin Türleri, Söz Sanatları ve Anlatım Bozuklukları', 'Edebî türler ve yapısal anlatım bozuklukları'),
    ],

    // ==================== MATEMATİK (1-8) ====================
    '1_matematik': [
      ('Uzamsal İlişkiler ve Tartma', 'Yer-yön kavramları, eş nesneler ve hafif-ağır'),
      ('Doğal Sayılar (20’ye Kadar)', 'Rakamları okuma, yazma ve ritmik sayma'),
      ('Doğal Sayılarla Toplama İşlemi', '20’ye kadar olan sayılarla toplama'),
      ('Doğal Sayılarla Çıkarma İşlemi', ' Eksilme anlamı ve zihinden çıkarma'),
      ('Kesirler, Zaman ve Paralarımız', 'Bütün-yarım kavramı, tam saatler ve TL'),
      ('Geometrik Cisimler, Şekiller ve Veri', 'Üçgen, kare, çember, örüntüler ve tablo okuma'),
    ],
    '2_matematik': [
      ('Doğal Sayılar (100’e Kadar)', 'Basamak değeri, deste-düzine ve ritmik sayma'),
      ('Doğal Sayılarla Toplama ve Çıkarma', 'Eldeli toplama, onluk bozarak çıkarma'),
      ('Sıvı Ölçme ve Geometrik Cisimler', 'Standart olmayan sıvı ölçme, küp, prizma, küre'),
      ('Doğal Sayılarla Çarpma ve Bölme', 'Tekrarlı toplama olarak çarpma ve gruplama'),
      ('Kesirler, Zaman Ölçme ve Paralarımız', 'Bütün, yarım, çeyrek; saat-dakika ve paralarımız'),
      ('Veri Toplama, Uzunluk ve Tartma', 'Çetele-sıklık tablosu, metre-santimetre ve kilogram'),
    ],
    '3_matematik': [
      ('Üç Basamaklı Doğal Sayılar', 'Yüzlük-onluk-birlik, yuvarlama ve Romen rakamları'),
      ('Doğal Sayılarla Toplama ve Çıkarma', 'Üç basamaklı sayılarla işlemler ve tahmin'),
      ('Veri İşleme, Çarpma ve Bölme', 'Şekil-nesne grafiği, çarpım tablosu ve bölme'),
      ('Kesirler, Zaman ve Paralarımız', 'Birim kesir, saat-dakika problemleri, lira-kuruş'),
      ('Geometrik Cisimler, Şekiller ve Açılar', 'Yüz-köşe-ayrıt, simetri ve açı kavramı'),
      ('Uzunluk, Çevre, Alan, Tartma ve Sıvı Ölçme', 'Metre-km, şekillerin çevresi, gram-kg ve litre'),
    ],
    '4_matematik': [
      ('Doğal Sayılar (4, 5 ve 6 Basamaklı)', 'Bölükler, basamak değeri, sıralama ve örüntüler'),
      ('Doğal Sayılarla Toplama ve Çıkarma', 'Dört basamaklı sayılarla işlemler ve problem çözme'),
      ('Doğal Sayılarla Çarpma ve Bölme', 'Üç basamaklı çarpma, kalansız/kalanlı bölme'),
      ('Kesirler ve Kesirlerle İşlemler', 'Basit, bileşik, tam sayılı kesirler ve toplama-çıkarma'),
      ('Zaman Ölçme ve Veri İşleme', 'Saat-dakika-saniye, yıl-ay-gün ve sütun grafiği'),
      ('Geometrik Cisimler, Açılar, Çevre ve Alan', 'Açı ölçümü, üçgen/kare/dikdörtgen çevre ve alanı'),
    ],
    '5_matematik': [
      ('Geometrik Şekiller', 'Temel geometrik çizimler, açılar, çokgenler ve çember'),
      ('Sayılar ve Nicelikler (1. Bölüm)', 'Çok basamaklı doğal sayılar ve dört işlem'),
      ('Sayılar ve Nicelikler (2. Bölüm)', 'Kesirler, ondalık gösterim ve yüzdeler'),
      ('Geometrik Nicelikler', 'Dikdörtgenin çevresi ve alanı ile tahmin becerileri'),
      ('İstatistiksel Araştırma Süreci', 'Kategorik veri toplama, sıklık tablosu ve sütun grafiği'),
      ('İşlemlerle Cebirsel Düşünme ve Olasılık', 'Eşitliğin korunumu, işlem önceliği ve olasılık spektrumu'),
    ],
    '6_matematik': [
      ('Doğal Sayılarla İşlemler, Çarpanlar ve Katlar', 'Üslü ifadeler, işlem önceliği, bölünebilme ve asal sayılar'),
      ('Kümeler ve Tam Sayılar', 'Kümelerde birleşim-kesişim, sayı doğrusu ve mutlak değer'),
      ('Kesirlerle İşlemler ve Ondalık Gösterim', 'Kesirlerde dört işlem, ondalık çarpma-bölme ve oran'),
      ('Cebirsel İfadeler ve Veri Analizi', 'Cebirsel ifadeler, aritmetik ortalama ve açıklık'),
      ('Açılar ve Alan Ölçme', 'Komşu-tümler-bütünler açılar, üçgen ve paralelkenar alanı'),
      ('Çember, Geometrik Cisimler ve Sıvı Ölçme', 'Çemberin uzunluğu, prizmaların hacmi ve litre-dm³ ilişkisi'),
    ],
    '7_matematik': [
      ('Tam Sayılarla İşlemler', 'Tam sayılarla toplama, çıkarma, çarpma, bölme ve üslü nicelikler'),
      ('Rasyonel Sayılar ve İşlemler', 'Rasyonel sayıların sayı doğrusunda gösterimi ve çok adımlı işlemler'),
      ('Cebirsel İfadeler, Eşitlik ve Denklem', 'Birinci dereceden bir bilinmeyenli denklemler ve örüntüler'),
      ('Oran-Orantı ve Yüzdeler', 'Doğru-ters orantı ve yüzde hesaplamaları'),
      ('Doğrular, Açılar, Çokgenler ve Çember-Daire', 'Paralel doğrular, dörtgenler, çemberde açı ve dairenin alanı'),
      ('Veri Analizi ve Cisimlerin Görünümleri', 'Çizgi ve daire grafiği, farklı yönlerden görünümler'),
    ],
    '8_matematik': [
      ('Çarpanlar, Katlar ve Üslü İfadeler', 'EBOB-EKOK, aralarında asal sayılar ve bilimsel gösterim'),
      ('Kareköklü İfadeler ve Veri Analizi', 'Karekök işlemleri ve çizgi/sütun/daire grafikleri'),
      ('Basit Olayların Olma Olasılığı ve Cebirsel İfadeler', 'Olasılık hesabı, özdeşlikler ve çarpanlara ayırma'),
      ('Doğrusal Denklemler ve Eşitsizlikler', 'Koordinat sistemi, eğim ve bir bilinmeyenli eşitsizlikler'),
      ('Üçgenler, Eşlik ve Benzerlik', 'Açı-kenar bağıntıları, Pisagor bağıntısı ve benzerlik oranı'),
      ('Dönüşüm Geometrisi ve Geometrik Cisimler', 'Öteleme-yansıma, dik prizma, silindir, piramit ve koni'),
    ],

    // ==================== HAYAT BİLGİSİ (1-3) ====================
    '1_hayat_bilgisi': [
      ('Okulumuzda Hayat', 'Okula uyum, tanışma, sınıf kuralları ve okul kaynakları'),
      ('Evimizde Hayat', 'Aile bireyleri, evimizin adresi ve ev içi sorumluluklar'),
      ('Sağlıklı Hayat', 'Kişisel bakım, dengeli beslenme ve mevsimine uygun giyinme'),
      ('Güvenli Hayat', 'Trafik kuralları, acil durum numaraları ve teknoloji güvenliği'),
      ('Ülkemizde Hayat', 'Bayrağımız, İstiklâl Marşı, Atatürk ve millî bayramlarımız'),
      ('Doğada Hayat', 'Bitkiler, hayvanlar, mevsimler ve geri dönüşüm bilinci'),
    ],
    '2_hayat_bilgisi': [
      ('Okulumuzda Hayat', 'Bireysel farklılıklar, grup çalışmaları ve demokratik kurallar'),
      ('Evimizde Hayat', 'Akrabalık ilişkileri, istek-ihtiyaç ayrımı ve tasarruf'),
      ('Sağlıklı Hayat', 'Sağlık kurumları, hijyen ve fiziksel egzersizin önemi'),
      ('Güvenli Hayat', 'Ulaşım araçlarında güvenlik ve güvenli oyun alanları'),
      ('Ülkemizde Hayat', 'Haritada Türkiye, kültürel mirasımız ve üretim faaliyetleri'),
      ('Doğada Hayat', 'Doğal unsurlar, doğal afetlere hazırlık ve Dünya’nın hareketleri'),
    ],
    '3_hayat_bilgisi': [
      ('Okulumuzda Hayat', 'Güçlü yönlerimiz, arkadaşlık bağları ve meslekleri tanıma'),
      ('Evimizde Hayat', 'Komşuluk ilişkileri, kroki çizimi ve bütçe planlaması'),
      ('Sağlıklı Hayat', 'Bilinçli tüketici, gıda güvenliği ve temizlik alışkanlıkları'),
      ('Güvenli Hayat', 'Trafik işaretleri, kaza önlemleri ve olağanüstü durumlar'),
      ('Ülkemizde Hayat', 'Yönetim birimleri, ortak kullanım alanları ve Atatürk’ün kişilik özellikleri'),
      ('Doğada Hayat', 'Yön bulma yöntemleri, ekosistem dengesi ve doğayı koruma'),
    ],

    // ==================== FEN BİLİMLERİ (3-8) ====================
    '3_fen_bilimleri': [
      ('Gezegenimizi Tanıyalım', 'Dünya’nın küresel şekli ile kara, su ve hava katmanları'),
      ('Beş Duyumuz', 'Duyu organlarımızın görevleri ve sağlığını koruma yolları'),
      ('Kuvveti Tanıyalım', 'Hareket türleri ile itme ve çekme kuvvetlerinin etkileri'),
      ('Maddeyi Tanıyalım', 'Maddenin katı, sıvı, gaz hâlleri ve niteleyen özellikler'),
      ('Çevremizdeki Işık ve Sesler', 'Doğal-yapay ışık ve ses kaynakları'),
      ('Canlılar Dünyasına Yolculuk ve Elektrikli Araçlar', 'Canlı-cansız ayrımı ve güvenli elektrik kullanımı'),
    ],
    '4_fen_bilimleri': [
      ('Yer Kabuğu ve Dünya’mızın Hareketleri', 'Kayaçlar, fosiller, Dünya’nın dönme ve dolanma hareketleri'),
      ('Besinlerimiz', 'Besin içerikleri, sağlıklı beslenme ve zararlı alışkanlıklar'),
      ('Kuvvetin Etkileri', 'Mıknatısların kutupları ve kuvvetin şekil/yön değiştirici etkisi'),
      ('Maddenin Özellikleri', 'Kütle-hacim ölçümü, saf madde-karışım ve hâl değişimi'),
      ('Aydınlatma ve Ses Teknolojileri', 'Uygun aydınlatma, ışık ve ses kirliliğini önleme'),
      ('İnsan ve Çevre & Basit Elektrik Devreleri', 'Kaynak tasarrufu ve anahtar-ampul-pil devresi kurma'),
    ],
    '5_fen_bilimleri': [
      ('Gökyüzündeki Komşularımız ve Biz', 'Güneş, Dünya ve Ay’ın yapısı, hareketleri ve Ay’ın evreleri'),
      ('Kuvveti Tanıyalım', 'Dinamometre ile kuvvet ölçümü ve sürtünme kuvveti'),
      ('Canlıların Yapısına Yolculuk', 'Hücreden organizmaya ve destek-hareket sistemi'),
      ('Işığın Dünyası', 'Işığın doğrusal yayılması, tam gölge oluşumu'),
      ('Maddenin Doğası', 'Tanecikli yapı, ısı-sıcaklık ve hâl değişimleri'),
      ('Yaşamımızdaki Elektrik ve Sürdürülebilir Yaşam', 'Devre şemaları, geri dönüşüm ve çevre bilinci'),
    ],
    '6_fen_bilimleri': [
      ('Güneş Sistemi ve Tutulmalar', 'Gezegenlerin özellikleri, Güneş ve Ay tutulmaları'),
      ('Vücudumuzdaki Sistemler', 'Sindirim, dolaşım, solunum ve boşaltım sistemleri'),
      ('Kuvvet ve Hareket', 'Bileşke kuvvet, dengelenmiş kuvvetler ve sabit süratli hareket'),
      ('Madde ve Isı', 'Yoğunluk, ısı iletkeni-yalıtkanı ve yakıtlar'),
      ('Ses ve Özellikleri', 'Sesin farklı ortamlarda yayılması, sürati ve yalıtımı'),
      ('Denetleyici Sistemler ve Elektriğin İletimi', 'Sinir sistemi, iç salgı bezleri ve elektriksel direnç'),
    ],
    '7_fen_bilimleri': [
      ('Güneş Sistemi ve Ötesi', 'Uzay araştırmaları, gök cisimleri, yıldızlar ve galaksiler'),
      ('Hücre ve Bölünmeler', 'Hayvan-bitki hücresi, mitoz ve mayoz bölünme'),
      ('Kuvvet ve Enerji', 'Kütle-ağırlık ilişkisi, iş, kinetik ve potansiyel enerji'),
      ('Saf Madde ve Karışımlar', 'Atomun yapısı, elementler, bileşikler ve karışımları ayırma'),
      ('Işığın Madde ile Etkileşimi', 'Işığın soğurulması, düz-çukur-tümsek aynalar ve kırılma'),
      ('Canlılarda Üreme ve Elektrik Devreleri', 'İnsanda/bitki-hayvanlarda gelişim, seri ve paralel bağlama'),
    ],
    '8_fen_bilimleri': [
      ('Mevsimler ve İklim', 'Mevsimlerin oluşumu, eksen eğikliği ve hava olayları'),
      ('DNA ve Genetik Kod', 'Kalıtım, çaprazlamalar, mutasyon, modifikasyon ve biyoteknoloji'),
      ('Basınç', 'Katı, sıvı ve gaz basıncını etkileyen değişkenler'),
      ('Madde ve Endüstri', 'Periyodik sistem, fiziksel-kimyasal değişimler, asitler ve bazlar'),
      ('Basit Makineler', 'Makaralar, kaldıraçlar, eğik düzlem ve çıkrık sistemleri'),
      ('Enerji Dönüşümleri ve Elektrik Yükleri', 'Besin zinciri, fotosentez, solunum ve elektriklenme'),
    ],

    // ==================== SOSYAL BİLGİLER (4-7) & İNKILAP (8) ====================
    '4_sosyal_bilgiler': [
      ('Birey ve Toplum', 'Resmî kimlik belgesi, kronoloji, ilgi alanları ve empati'),
      ('Kültür ve Miras', 'Aile tarihi, millî kültür ögeleri ve Millî Mücadele kahramanları'),
      ('İnsanlar, Yerler ve Çevreler', 'Yönler, harita-kroki, hava durumu ve doğal afetler'),
      ('Bilim, Teknoloji ve Toplum', 'Teknolojik ürünlerin zaman içindeki gelişimi ve mucitler'),
      ('Üretim, Dağıtım ve Tüketim', 'İstek-ihtiyaç, bilinçli tüketici, bütçe ve israfı önleme'),
      ('Etkin Vatandaşlık ve Küresel Bağlantılar', 'Çocuk hakları, bağımsızlık sembolleri ve dünya ülkeleri'),
    ],
    '5_sosyal_bilgiler': [
      ('Birlikte Yaşamak', 'Gruplar, rollerimiz, kültürel birliktelik ve yardımlaşma'),
      ('Evimiz Dünya', 'Göreceli konum, yeryüzü şekilleri, iklim ve doğal afetler'),
      ('Ortak Mirasımız', 'Anadolu ve Mezopotamya uygarlıkları ile somut/somut olmayan miras'),
      ('Yaşayan Demokrasimiz', 'Cumhuriyetin nitelikleri, temel hak ve sorumluluklarımız'),
      ('Hayatımızdaki Ekonomi', 'Kaynakların verimli kullanımı, bütçe ve ekonomik faaliyetler'),
      ('Teknoloji ve Sosyal Bilimler', 'Dijital vatandaşlık, güvenli internet ve bilimsel araştırma'),
    ],
    '6_sosyal_bilgiler': [
      ('Birey ve Toplum', 'Değişen roller, önyargıları kırma ve toplumsal dayanışma'),
      ('Kültür ve Miras', 'Orta Asya ilk Türk devletleri, İslamiyet’in doğuşu ve Türk-İslam devletleri'),
      ('İnsanlar, Yerler ve Çevreler', 'Koordinat sistemi, Türkiye’nin fiziki coğrafyası ve iklimler'),
      ('Bilim, Teknoloji ve Toplum', 'Sosyal bilimler, telif-patent hakları ve bilimsel etik'),
      ('Üretim, Dağıtım ve Tüketim', 'Doğal kaynaklarımız, vergi bilinci ve nitelikli insan gücü'),
      ('Etkin Vatandaşlık ve Küresel Bağlantılar', 'Yönetim biçimleri, üç kuvvet ve uluslararası ilişkiler'),
    ],
    '7_sosyal_bilgiler': [
      ('İletişim ve İnsan İlişkileri', 'Olumlu iletişim, medya okuryazarlığı ve iletişim özgürlüğü'),
      ('Türk Tarihinde Yolculuk', 'Osmanlı Devleti’nin kuruluşu, yükselişi, fetihler ve ıslahatlar'),
      ('Ülkemizde Nüfus', 'Nüfusun dağılışı, göçün nedenleri/sonuçları ve yerleşme özgürlüğü'),
      ('Zaman İçinde Bilim', 'Yazının icadı, Türk-İslam bilginleri, Rönesans ve Aydınlanma Çağı'),
      ('Ekonomi ve Sosyal Hayat', 'Toprak yönetimi, vakıf kültürü, meslek edindirme ve dijital ticaret'),
      ('Yaşayan Demokrasi ve Ülkeler Arası Köprüler', 'Demokrasinin gelişimi ve küresel sorunlara çözümler'),
    ],
    '8_inkilap_tarihi': [
      ('Bir Kahraman Doğuyor', 'Uyanan Avrupa, sarsılan Osmanlı ve Mustafa Kemal’in fikir hayatı'),
      ('Millî Uyanış: Bağımsızlık Yolunda Adımlar', 'I. Dünya Savaşı, Mondros, cemiyetler, genelge ve kongreler'),
      ('Millî Bir Destan: Ya İstiklâl Ya Ölüm!', 'TBMM’nin açılması, Doğu-Güney-Batı cepheleri ve Mudanya/Lozan'),
      ('Atatürkçülük ve Çağdaşlaşan Türkiye', 'Atatürk ilkeleri ile siyasi, hukuki, eğitim ve ekonomik inkılaplar'),
      ('Demokratikleşme Çabaları', 'Çok partili hayata geçiş denemeleri ve cumhuriyete yönelik tehditler'),
      ('Atatürk Dönemi Türk Dış Politikası ve Sonrası', 'Yurtta sulh cihanda sulh ilkesi, Hatay’ın katılması ve II. Dünya Savaşı'),
    ],

    // ==================== İNGİLİZCE (2-8) ====================
    '2_ingilizce': [
      ('Words & Friends', 'İngilizcede tanıdık kelimeler ve tanışma ifadeleri'),
      ('In the Classroom & Numbers', 'Sınıf yönergeleri ve 1-10 arası sayılar'),
      ('Colors & At the Playground', 'Renkler ve oyun alanı eylemleri'),
      ('Body Parts & Pets', 'Vücudun bölümleri ve evcil hayvanlar'),
      ('Fruit & Animals', 'Meyveler, hayvanlar ve sevilenleri ifade etme'),
    ],
    '3_ingilizce': [
      ('Greeting & My Family', 'Selamlaşma, alfabemiz, 1-20 sayıları ve aile bireyleri'),
      ('People I Love & Feelings', 'Sıfatlarla dış görünüş ve duyguları ifade etme'),
      ('Toys, Games & My House', 'Oyuncaklar, renkler ve evin bölümleri'),
      ('In My City & Transportation', 'Şehirdeki yerler ve ulaşım araçları'),
      ('Weather & Nature', 'Hava durumu ve doğadaki hayvanlar'),
    ],
    '4_ingilizce': [
      ('Classroom Rules & Nationality', 'Sınıf kuralları, 1-50 sayıları, ülkeler ve milletler'),
      ('Cartoon Characters & Free Time', 'Yetenekler (can/can’t) ve boş zaman etkinlikleri'),
      ('My Day & Fun with Science', 'Günlük rutinler, saatler ve basit deney yönergeleri'),
      ('Jobs & My Clothes', 'Meslekler, mevsimler, hava durumu ve kıyafetler'),
      ('My Friends & Food and Drinks', 'Fiziksel betimleme ve yiyecek-içecek kalıpları'),
    ],
    '5_ingilizce': [
      ('Hello! & My Town', 'Dersler, ülkeler ve şehirde yön tarif etme'),
      ('Games and Hobbies & My Daily Routine', 'Oyunlar, hobiler ve geniş zamanda günlük rutinler'),
      ('Health & Movies', 'Hastalıklar, tavsiyeler (should) ve film türleri'),
      ('Party Time & Fitness', 'Aylar, doğum günü izinleri ve spor aktiviteleri'),
      ('The Animal Shelter & Festivals', 'Şimdiki zamanla barınak hayvanları ve bayramlar'),
    ],
    '6_ingilizce': [
      ('Life & Yummy Breakfast', 'Günlük rutinler, tarih-saat ve kahvaltı alışkanlıkları'),
      ('Downtown & Weather and Emotions', 'Karşılaştırma sıfatları (comparatives) ve hava durumu'),
      ('At the Fair & Occupations', 'Lunapark ifadeleri, meslekler ve geçmiş zaman (was/were)'),
      ('Holidays & Bookworms', 'Geçmiş zamanda tatil anıları ve kitap kurdu kalıpları'),
      ('Saving the Planet & Democracy', 'Çevreyi koruma önerileri ve seçim-demokrasi kavramları'),
    ],
    '7_ingilizce': [
      ('Appearance and Personality & Sports', 'Dış görünüş, kişilik özellikleri ve spor dalları'),
      ('Biographies & Wild Animals', 'Ünlülerin hayat hikâyeleri ve vahşi yaşamı koruma'),
      ('Television & Celebrations', 'TV tercihleri ve kutlama-davet organizasyonu'),
      ('Dreams & Public Buildings', 'Gelecek tahminleri (will) ve kamu binaları'),
      ('Environment & Planets', 'Çevre sorunları (must) ve Güneş sistemi gezegenleri'),
    ],
    '8_ingilizce': [
      ('Friendship & Teen Life', 'Arkadaşlık özellikleri, davet kabul/red ve gençlik rutinleri'),
      ('In the Kitchen & On the Phone', 'Yemek tarifleri (süreç zarfları) ve telefon görüşmeleri'),
      ('The Internet & Adventures', 'İnternet alışkanlıkları ve doğa sporları karşılaştırmaları'),
      ('Tourism & Chores', 'Turistik mekânlar (Present Perfect) ve ev içi sorumluluklar'),
      ('Science & Natural Forces', 'Bilimsel gelişmeler ve doğal afetlere karşı önlemler'),
    ],

    // ==================== DİN KÜLTÜRÜ (4-8) ====================
    '4_din_kulturu': [
      ('Günlük Hayattaki Dinî İfadeler', 'Selamlaşma, şükür ve dua ifadeleri'),
      ('İslam’ı Tanıyalım', 'İmanın ve İslam’ın şartları'),
      ('Güzel Ahlak', 'Sevgi, saygı, doğruluk ve anne-babaya iyilik'),
      ('Hz. Muhammed’i Tanıyalım', 'Peygamberimizin ailesi, çocukluğu ve örnek ahlakı'),
      ('Din ve Temizlik', 'Beden, elbise ve çevre temizliğinin önemi'),
    ],
    '5_din_kulturu': [
      ('Allah İnancı', 'Evrendeki düzen, Allah’ın birliği ve güzel isimleri'),
      ('Ramazan ve Oruç', 'Ramazan ayının önemi, yardımlaşma ve kültürümüz'),
      ('Adap ve Nezaket', 'İletişim, sofra ve selamlaşma adabı'),
      ('Hz. Muhammed ve Aile Hayatı', 'Peygamberimizin aile içi örnek davranışları'),
      ('Çevremizde Dinin İzleri', 'Mimari, musiki ve edebiyatımızda dinî motifler'),
    ],
    '6_din_kulturu': [
      ('Peygamber ve İlahi Kitap İnancı', 'Peygamberlerin sıfatları ve kutsal kitaplar'),
      ('Namaz', 'Namaz ibadetinin önemi, hazırlık şartları ve kılınışı'),
      ('Zararlı Alışkanlıklar', 'Sağlığı koruma ve zararlı alışkanlıklardan kaçınma'),
      ('Hz. Muhammed’in Hayatı', 'Mekke ve Medine yılları ile sosyal barış'),
      ('Temel Değerlerimiz', 'Vatan, millet, bayrak sevgisi ve dinî bayramlar'),
    ],
    '7_din_kulturu': [
      ('Melek ve Ahiret İnancı', 'Varlıklar âlemi, melekler ve ahiret bilinci'),
      ('Hac ve Kurban', 'Hac ibadetinin mekânları ve kurbanın paylaşım yönü'),
      ('Ahlaki Davranışlar', 'Adalet, dostluk, dürüstlük, sabır ve öz denetim'),
      ('Allah’ın Kulu ve Elçisi: Hz. Muhammed', 'Peygamberimizin insani ve peygamberlik yönü'),
      ('İslam Düşüncesinde Yorumlar', 'İnanç ve fıkıh yorumlarının kültürel zenginliği'),
    ],
    '8_din_kulturu': [
      ('Kader İnancı', 'Kader ve kaza kavramları, evrensel yasalar ve insan iradesi'),
      ('Zekât ve Sadaka', 'Paylaşma, yardımlaşma, zekât, sadaka ve infak bilinci'),
      ('Din ve Hayat', 'Dinin birey-toplum üzerindeki etkisi ve temel gayeleri'),
      ('Hz. Muhammed’in Örnekliği', 'Doğruluk, merhamet, istişare, cesaret ve hakkaniyet'),
      ('Kur’an-ı Kerim ve Özellikleri', 'İslam dininin temel kaynakları ve Kur’an’ın ana konuları'),
    ],
  };

  static const Map<String, List<(String, String)>> _fallbackTemplatesByCourse = {
    'ingilizce': [
      ('Greetings & Introductions', 'Tanışma ve temel iletişim ifadeleri'),
      ('Numbers, Colors & Classroom', 'Sayılar, renkler ve sınıf içi yönergeler'),
      ('My Family & Friends', 'Aile bireyleri ve yakın çevremiz'),
      ('Animals & Nature', 'Hayvanlar ve doğayı tanıma'),
      ('Daily Routines & Food', 'Günlük yaşam ve beslenme kelimeleri'),
    ],
  };
}
