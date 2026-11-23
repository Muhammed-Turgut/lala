# Lala

## Proje fikri

Lala, öğretmenlerin günlük idari ve iletişim yükünü azaltırken aile ile okul
arasındaki iş birliğini güçlendirmek için tasarlanan bir mobil uygulamadır.
WhatsApp gibi genel amaçlı sohbet uygulamalarının yerine, okul-aile iletişimine
özel ve öğrencinin sınıf yaşamı etrafında düzenlenen bir alan sunmayı hedefler.

## Çözdüğü sorun

Yoklama, öğrencinin kazanımlarını takip etme, ödevlerle ilgili soruları yanıtlama
ve duyuruları ailelere ulaştırma gibi işler farklı kanallara dağılabiliyor.
Öğretmenler aynı bilgiyi tekrar tekrar paylaşmak veya tek tek soruları
yanıtlamak zorunda kalabiliyor; aileler de çocuklarıyla ilgili doğru bilgiye
ulaşmakta zorlanabiliyor.

## Hedeflenen özellikler

Aşağıdaki akışlar ürün vizyonunu anlatır; uygulamanın bugün tüm bu özelliklere
sahip olduğu anlamına gelmez.

- **Yoklama ve anlık bilgilendirme:** Öğretmen okul veya ders yoklamasını
  uygulamadan alabilir. Öğrencinin gelmediği kaydedildiğinde, ilgili veliye aynı
  gün otomatik bilgilendirme gönderilmesi hedeflenir. Yoklama bilgisi yalnızca
  ilgili aileyle paylaşılır.
- **Kazanım takibi:** Öğretmen, öğrencinin ders kazanımlarındaki durumunu
  düzenli biçimde kaydedip takip edebilir. Aileler de çocuklarının hangi
  konularda ilerlediğini ve nerede desteğe ihtiyaç duyduğunu özel olarak
  görebilir.
- **Sınıf grupları ve ödev desteği:** Öğretmen çözümlü örnekleri, ödev
  açıklamalarını ve sınıf duyurularını ilgili sınıf grubunda paylaşabilir. Bir
  veli ödevi anlamadığında, öğretmeni arayıp aynı açıklamayı tekrar istemek
  yerine grup içindeki paylaşımı inceleyebilir ve sorusunu ilgili yerde
  sorabilir. Böylece verilen yanıt sınıftaki diğer ailelere de yardımcı
  olabilir. Grubun ortak kullanımına uygun olmayan öğrenciye özel konular
  bireysel paylaşılır.
- **Düzenli okul-aile iletişimi:** Sınıfla ilgili duyurular ve sorular, kişisel
  sohbetlerin arasında kaybolmak yerine okul iletişimine ayrılmış bir yerde
  toplanır.
- **Ders Programı (Ders Çizelgesi):** Hem veli hem de öğretmen ekranlarında yer
  alacak günlük/haftalık ders programı alanı. Velilerin çocuklarının günlük ders
  akışını takip edebileceği, öğretmenlerin ise gün içindeki ders saatlerini ve
  ilgili sınıflarını görüntüleyebileceği modül.

### Veli Ana Sayfası ve Kazanım / İlerleme Akışı (Detaylı Tasarım)

Veli ana sayfasında (`ParentMainView`) ve Öğrenme sekmesinde (`ParentLearnView`) yer alacak kazanım ve ilerleme modülü şu yapıya sahip olacaktır:
- **Ders Bazlı Genel Görünüm:** Matematik, Türkçe, Fen Bilimleri, Sosyal Bilgiler gibi derslerin kartları ve her dersin genel tamamlama yüzdesi / ilerleme çubuğu.
- **Ders Programı Modülü:** Çocuğun günlük ve haftalık ders saatleri, ilgili ders ve öğretmen bilgilerinin yer aldığı akış.
- **Akıllı Çanta Hazırlığı Bildirimi (Gelecek Özellik):** Akşamları (ertesi günün ders programına göre) ve sabahları veliye "Çocuğunuzun okul çantası bugünkü ders programına göre hazırlandı mı?" şeklinde yönlendirici hatırlatma bildirimlerinin gönderilmesi.
- **Konu Kazanımları Detayı:** Her dersin altında o hafta işlenen veya tamamlanan kazanımlar (Örn: Matematik > Kesirlerle İşlemler > %80 Tamamlandı).
- **Destek Gereken Konular (Eyleme Dönük Uyarılar):** Öğretmenin işaretlediği veya sistemin analiz ettiği, öğrencinin zorlandığı ve ek desteğe ihtiyaç duyduğu konuların veliye özel olarak vurgulanması.
- **Öğretmen Tavsiyeleri / Notları:** İlgili kazanım veya ödev için öğretmenin veliye özel eklediği yönlendirici açıklamalar.

### Veli Sınıf Ekranı (`ParentClassView`) ve Karatahta Ödev Panosu (Detaylı Tasarım)

Veli Sınıf sekmesinde (`ParentClassView`) yer alan modüller şu yapıya sahiptir:
- **Çoklu Öğrenci Çip Seçicisi (`StudentSelectorWidget`):** Velinin birden fazla çocuğu varsa (Örn: *Zeynep 4-A / Ahmet 2-B*) tek tıkla ilgili çocuğun sınıf ekranına geçiş yapabilmesi.
- **Sınıf Karatahtası Ödev Panosu (`_buildClassBlackBoard`):** Arka planda gerçek sınıf karatahtası (`blackboard_image.webp`) görseli üzerinde tebeşir estetiğiyle sunulan Sınıf Adı, Öğrenci Adı ve Günün Ödevleri özeti (maksimum 2 ödev gösterimi ve *"Tüm Ödevleri Gör"* `CustomButton` yönlendirmesi).
- **Sınıf Duyuruları & Çözümlü Ödev Akışı (`_buildFeedItem`):** Öğretmenin yayınladığı duyuru, ödev açıklamaları ve çözümlü soru örnekleri kartları (*"İncele / Soru Sor"* aksiyon butonu ile).
- **Sınıf ve Branş Öğretmenleri Kadrosu (`_buildTeacherCard`):** Sınıf öğretmeni ve ders öğretmenlerinin listesi, veli görüşme gün/saatleri ve doğrudan mesaj gönderme butonları.

### Veli Mesajlar Ekranı (`ParentMessageView`) ve İletişim Akışı (Detaylı Tasarım)

Veli Mesajlar sekmesinde (`ParentMessageView`) yer alan iletişim modülü şu yapıya sahiptir:
- **Tek Birleşik Gelen Kutusu:** Velinin tüm öğretmen sohbetlerini ve sınıf grubu duyurularını tek bir yerde toplayan birleşik mesajlaşma akışı.
- **Arama Barı (`CustomTextField`):** Öğretmen adı veya mesaj içeriğinde hızlı arama yapma alanı.
- **Kategori Çipleri:** `Tümü`, `Öğretmenler` (1'e 1 özel öğretmen sohbetleri), `Sınıf Grupları` (4-A Veli Grubu) ve `Okul Duyuruları`.
- **Sohbet Listesi Kartları (`_buildChatItem`):** Öğretmen/Grup avatarı, çevrim içi göstergesi, öğretmen adı & branşı, son mesaj özeti, tarih/saat bilgisi ve okunmamış mesaj sayısı rozeti.
- **Bireysel Sohbet Detay Ekranı (`ChatDetailView`):** Seçilen sohbet kartına tıklandığında açılan 1'e 1 mesajlaşma akışı (`CustomTextField` + `CustomButton` gönder düğmesi ile).

### Veli Profil Ekranı (`ParentProfileView`) ve Aile Kontrol Merkezi (Detaylı Tasarım)

Veli Profil sekmesinde (`ParentProfileView`) yer alan modüller şu yapıya sahiptir:
- **Veli Profil Header Kartı:** Veli avatarı, adı soyadı (*Zeynep Yılmaz*), e-posta bilgisi ve 3D neobrutalist kart tasarımı.
- **Çocuklarım & Aile Yönetimi:** Kayıtlı öğrencilerin sınıf, şube ve sağlık/alerji notları (*Zeynep Yılmaz - Fıstık Alerjisi*).
- **Öğrenci Kodu İle Bağlanma (`Join Code`):** Öğretmenin veya okulun verdiği özel öğrenci kodu (`LL-9482-ZX`) ile yeni öğrenci ekleme diyaloğu.
- **Eş / İkincil Veli Davet Etme (`Co-Parent Code`):** Anne/Baba için ikincil veli davet kodu üretme diyaloğu.
- **Akıllı Bildirim & Sessiz Saat Ayarları:** Akıllı çanta hatırlatıcısı (akşam 20:00 / sabah 07:30) ve Sessiz Saatler (gece 21:00 - 07:00 bildirimleri sessize alma).
- **Destek & Hesap İşlemleri:** SSS, Gizlilik Politikası, Güvenli Çıkış Yap ve Onay Diyaloglu Hesabı Sil (`CustomButton`).

### Öğretmen Ana Sayfası (`TeacherMainView`) ve Ders Programı Akışı (Detaylı Tasarım)

Öğretmen ana sayfasında (`TeacherMainView`) yer alan modüller şu yapıya sahiptir:
- **Günlük Ders Çizelgesi (`ScheduleSectionWidget`):** Öğretmenin gün içindeki ders saatleri, gireceği sınıflar ve derslik bilgileri.
- **Hızlı Yoklama ve Akış Erişimi:** Ders programı kartı üzerinden ilgili ders saatine tıklayarak doğrudan sınıf yoklamasına ve kazanım takibine erişim kolaylığı.
- **Sınıf Duyurusu Oluşturma & Paylaşım:** Sınıf panosuna tebeşir estetiğinde duyuru ve ödev ekleme hızlı erişim kartı.

### Öğretmen Sınıflarım Ekranı (`TeacherClassesView`) ve Ders Yönetimi (Detaylı Tasarım)

Öğretmen Sınıflarım sekmesinde (`TeacherClassesView`) yer alan modüller şu yapıya sahiptir:
- **Sorumlu Olunan Sınıflar Listesi:** 4-A Matematik, 2-B Matematik gibi öğretmenin girdiği sınıfların ders kartları ve mevcudiyet özeti.
- **Sınıf Karatahtası Ödev ve Duyuru Panosu:** Sınıfa özel yayınlanan ödevler, çözümlü soru örnekleri ve tebeşir düzenleme panosu.
- **Ödev Düzenleme ve Silme Modülü (`_showEditHomeworkBottomSheet`):** Öğretmenin yayınladığı ödevlerde yapılan hataları düzeltmesi, ödev detaylarını güncellemesi ve silmesi için modal alt panel.
- **Sınıf Duyurusu Yayınlama ve Yönetim Modülü (`_showEditFeedBottomSheet`):** Öğretmenin sınıfa özel yeni duyuru yayınlaması, mevcut duyuruları düzenlemesi veya silmesi için neobrutalist modal panel.
- **Sınıf Fotoğraf Galerisi Modülü (`_buildClassGallery`):** Sınıf içi etkinlik, müze gezisi ve ders sergisi fotoğraflarının yatay akışla sunulması ve `CustomButton` ile fotoğrafların albüme eklenmesi.

### Öğretmen Yoklama Ekranı (`TeacherAttendanceView`) ve Devamsızlık Takibi (Detaylı Tasarım)

Öğretmen Yoklama sekmesinde (`TeacherAttendanceView`) yer alan modüller şu yapıya sahiptir:
- **Tarih & Ders Seçici:** İlgili tarih ve ders saati bazında sınıf listesini getirme.
- **Öğrenci Durum Seçicisi:** Her öğrenci için Var / Yok / Mazeretli durum butonları.
- **Anlık Veli Bildirimi Gönder:** Yoklama kaydedildiğinde gelmeyen öğrencilerin velilerine otomatik devamsızlık bildirimi iletme aksiyonu (`CustomButton`).

### Öğretmen Mesajlar Ekranı (`TeacherMessageView`) ve İletişim Akışı (Detaylı Tasarım)

Öğretmen Mesajlar sekmesinde (`TeacherMessageView`) yer alan modüller şu yapıya sahiptir:
- **Birleşik İletişim Akışı:** Velilerle 1'e 1 özel mesajlaşmalar ve Sınıf Veli Grupları duyuru kanalları.
- **Arama Barı (`CustomTextField`) & Kategori Çipleri:** `Tümü`, `Veliler`, `Sınıf Grupları` ve `Okul Yönetimi`.

### Öğretmen Profil Ekranı (`TeacherProfileView`) ve Öğretmen Kontrol Merkezi (Detaylı Tasarım)

Öğretmen Profil sekmesinde (`TeacherProfileView`) yer alan modüller şu yapıya sahiptir:
- **Öğretmen Profil Kartı:** Öğretmen avatarı, adı soyadı (*Canan Arslan*), branşı (*Sınıf Öğretmeni*) ve okul bilgisi.
- **Veli Görüşme Saatleri Ayarı:** Velilerin randevu alabileceği haftalık uygun görüşme gün ve saatlerinin belirlenmesi.
- **Bildirim & Hesabım İşlemleri:** Sessiz saatler ayarı, şifre güncelleme, destek ve Güvenli Çıkış Yap düğmesi (`CustomButton`).

## Rakip ve Dünya Standartları Analizi (ClassDojo, ParentSquare, Bloomz, E-Okul VBS)

Projenin ürün tasarımı, dünya çapındaki ve ulusal K-12 okul-aile iletişim platformlarının incelenmesiyle şekillendirilmiştir:
- **ClassDojo / ParentSquare Standartları:** Öğrenci katılım kodları (`Join Code`), ikincil veli erişim izinleri (`Co-Parenting`), öğretmen duyurularında otomatik çeviri altyapısı ve akıllı bildirim denetimleri.
- **Bloomz / Seesaw Standartları:** Sessiz saatler (`Quiet Hours 21:00 - 07:00`), öğrenci sağlık/alerji durum notları ve birebir öğretmen görüşme randevuları.
- **MEB E-Okul VBS Standartları:** Türkiye müfredatı ilkokul (6 ders) ve ortaokul (7 ders) zaman çizelgeleri, ders içi kazanım takibi ve anlık devamsızlık bildirimleri.

## Bilimsel dayanak

Bu fikir, uygulamanın etkisinin şimdiden kanıtlandığı anlamına gelmez. Paylaşılan
kaynaklar, bazı tasarım kararlarının neden anlamlı olduğunu destekler:

- Bergman ve Chan'ın ABD'de 22 ortaokul ve lisede 1.137 veliyle yürüttüğü
  randomize değerlendirmede, devamsızlık, eksik ödev ve notlarla ilgili SMS
  bilgilendirmeleri alan öğrenciler daha fazla derse katıldı (ortalama 312'ye
  karşı 278 ders), başarısız olunan ders sayısı da ortalama 0,97'den 0,71'e
  düştü (%27). Standart matematik ve okuma sınavlarında anlamlı etki bulunmadı.
  Bu sonuç, zamanında ve eyleme dönük okul-aile bilgilendirmesini destekler;
  Lala'nın aynı sonuçları vereceğini kanıtlamaz. Çalışmadaki mesajlar haftalık
  veya aylıktı; aynı gün otomatik yoklama bildiriminin etkisini doğrudan
  ölçmedi. [J-PAL araştırma özeti](https://www.povertyactionlab.org/evaluation/sending-text-messages-parents-improve-student-achievement-middle-and-high-schools-united) · [Makalenin DOI'si](https://doi.org/10.3368/jhr.56.1.1118-9837R1)
- Aile-okul iş birliğine ilişkin 77 müdahale çalışmasını kapsayan bir
  meta-analiz, bu müdahalelerin akademik başarı ve öğrenci davranışları üzerinde
  genel olarak olumlu etkiler buldu; okuldan eve iletişim, iş birliği ve çift
  yönlü iletişim de etkili bileşenler arasında yer aldı. Bu, iletişimin yalnızca
  mesaj göndermekten ibaret olmaması gerektiğini düşündürür.
  [Meta-analizin özeti](https://ifp.nyu.edu/2019/journal-article-abstracts/s10648-019-09509-w/) · [Makalenin DOI'si](https://doi.org/10.1007/s10648-019-09509-w)
- TALIS 2024 verilerinin özetinde alt ortaöğretim öğretmenlerinin %52'si fazla
  idari işi önemli bir stres kaynağı olarak belirtiyor. Bu bulgu öğretmen iş
  yükünü azaltmayı önemli bir ihtiyaç olarak gösterir; belirli bir uygulamanın
  ne kadar zaman kazandıracağını ölçmez.
  [TALIS 2024 OECD raporu](https://www.oecd.org/en/publications/2025/10/results-from-talis-2024_28fbde1d.html) · [Bulguların özeti](https://www.ei-ie.org/en/item/31815:using-artificial-intelligence-takeaways-from-talis-2024)

Verilen 2023 Eğitim Vizyonu özeti de Veli Bilgilendirme Sistemi üzerinden
öğretmen-veli-okul etkileşimi için yeni bir platformdan ve bürokratik iş yükünü
azaltma hedefinden söz ediyor. Bu bir politika hedefidir, uygulamanın etkisini
ölçen bilimsel bir çalışma değildir.
[2023 Eğitim Vizyonu özet sunumu](https://nazozdilekilkokulu.meb.k12.tr/meb_iys_dosyalar/16/01/718846/dosyalar/2023_04/29145615_2023-Egitim-Vizyonu.pdf)

Paylaşılan kaynaklar, kazanım takibi veya çözümlü ödevlerin sınıf grubunda
paylaşılmasının etkisini doğrudan incelemiyor. Bunlar Lala'nın ürün tasarımı
hedefleri; etkileri varsayılmamalı, pilotta ölçülmelidir.

## Başarıyı nasıl ölçeceğiz?

- Öğretmenlerin yoklama ve kazanım takibine harcadığı süre
- Veliye devamsızlık bilgisinin ulaşma süresi ve veli tarafından görülme oranı
- Tekrarlanan bireysel ödev sorularının ve telefon görüşmelerinin sayısı
- Ailelerin okuldan gelen bilgiye erişebilme ve öğretmenle iletişim kurabilme
  deneyimi

Hedefimiz yalnızca yeni bir mesajlaşma uygulaması sunmak değil; bu göstergelerde
iyileşme sağlayıp sağlamadığını pilot uygulamayla sınamaktır.
