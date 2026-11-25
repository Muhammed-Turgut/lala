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
- **Yapay Zekâ Destekli Ödev ve Otomatik Değerlendirme Modülü (`TeacherCreateHomeworkView` & `TeacherHomeworkAnalyticsView`):**
  Öğretmenlerin tam ekran üzerinden ders, sayfa aralığı (*Örn: Sayfa 42-48*), takvim/saat seçicili son teslim tarihi ve çalışma yaprağı PDF'i ekleyerek ödev yayınlaması. Şalter açıldığında öğrenciler yapılan ödevlerin fotoğrafını çeker, yapay zekâ görselleri analiz edip tüm sınıfı puanlar. Gönderilen ödevlerin teslim durumu (hangi öğrenciler yaptı/yapmadı) analiz ekranında takip edilebilir.
- **Öğretimi Zenginleştir:** Sesle hızlı ders notu alma (yapılandırılmış not ve sonraki dersin plan önerisi) ve kazanıma göre öğretmen onaylı soru varyasyonları üreten yapay zekâ soru bankası desteği.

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
- **Sorumlu Olunan Sınıflar & Ders Programı Yönetimi (`_buildScheduleManagementSection`):** Öğretmenin ders verdiği sınıfların listelenmesi, velilerin öğrencilerini bağlaması için sınıfa özel katılım kodu (`LL-4A-9482`) üretilmesi ve müstakil ders programı düzenleme ekranı yönlendirmesi.
- **Ders Programı Düzenleme Ekranı (`TeacherEditScheduleView`):** Öğretmenin Pazartesi - Cuma gün bazlı ders saatlerini, sınıfı, dersliği ve konu kazanımlarını ekleyip güncelleyebileceği neobrutalist yönetim ekranı (`CustomBackButton`, `CustomTextField`, `CustomButton`).
- **Veli Görüşme Saatleri Ayarı:** Velilerin randevu alabileceği haftalık uygun görüşme gün ve saatlerinin belirlenmesi.
- **Bildirim & Hesabım İşlemleri:** Sessiz saatler ayarı, şifre güncelleme, destek ve Güvenli Çıkış Yap düğmesi (`CustomButton`).

### Öğretimi Zenginleştir (Yapay Zekâ Destekli Öğretmen Modülü)

Öğretmenin ders hazırlığını ve ders sonu değerlendirme yükünü hafifletmek için tasarlanan yapay zekâ asistanı modülleri:
- **Sesle Not Alma:** Öğretmen ders sonunda 20 saniye konuşur (*"bugün şu konuda zorlandılar"*), uygulama bunu yapılandırılmış nota ve bir sonraki dersin plan önerisine çevirir.
- **Soru Bankası Üreticisi:** Öğretmen bir kazanım seçer, farklı zorlukta soru varyasyonları üretilir, sonra öğretmen onaylar. Yapay zekâ taslağı yazar, karar öğretmende kalır.

## Firebase İlişkisel Veri Mimarisi ve Koleksiyon Şemaları (Firestore Database Schema)

Geliştiricinin Firestore tarafında veri tabanı mimarisini inşa edebilmesi için tüm ekranların veri yapıları, ilişkileri (foreign key / references) ve koleksiyon detayları aşağıda tanımlanmıştır:

### 1. `parents` (Veli Koleksiyonu)
- **Path:** `/parents/{parentId}`
- **Alanlar:**
  - `uid`: `string` (Firebase Auth UID)
  - `name`: `string` ("Zeynep Yılmaz")
  - `email`: `string` ("zeynep.yilmaz@gmail.com")
  - `phone`: `string` ("05551112233")
  - `childrenIds`: `Array<string>` (Öğrenci ID referansları `["student_zeynep_1", "student_ahmet_2"]`)
  - `preferences`: `Map`
    - `smartBagNotification`: `bool` (true)
    - `attendanceInstantAlert`: `bool` (true)
    - `quietHoursEnabled`: `bool` (true)
  - `createdAt`: `Timestamp`

### 2. `teachers` (Öğretmen Koleksiyonu)
- **Path:** `/teachers/{teacherId}`
- **Alanlar:**
  - `uid`: `string` (Firebase Auth UID)
  - `name`: `string` ("Canan Arslan")
  - `email`: `string` ("canan.arslan@okul.k12.tr")
  - `phone`: `string` ("05554445566")
  - `branch`: `string` ("Sınıf Öğretmeni (4-A)")
  - `schoolName`: `string` ("Atatürk İlkokulu")
  - `assignedClassIds`: `Array<string>` (`["class_4a", "class_2b", "class_3c"]`)
  - `consultationDays`: `string` ("Salı & Perşembe")
  - `consultationHours`: `string` ("14:30 - 15:30")
  - `preferences`: `Map`
    - `quietHoursEnabled`: `bool` (true)
    - `lessonReminderEnabled`: `bool` (true)
    - `smartBagAlertEnabled`: `bool` (true)
  - `createdAt`: `Timestamp`

### 3. `classes` (Sınıflar Koleksiyonu)
- **Path:** `/classes/{classId}`
- **Alanlar:**
  - `classId`: `string` ("class_4a")
  - `className`: `string` ("4-A Sınıfı")
  - `grade`: `int` (4)
  - `branch`: `string` ("A")
  - `schoolName`: `string` ("Atatürk İlkokulu")
  - `mainTeacherId`: `string` (Ref: `teachers/{teacherId}`)
  - `joinCode`: `string` ("LL-4A-9482")
  - `studentCount`: `int` (24)

### 4. `students` (Öğrenciler Koleksiyonu)
- **Path:** `/students/{studentId}`
- **Alanlar:**
  - `studentId`: `string` ("student_zeynep_1")
  - `name`: `string` ("Zeynep Yılmaz")
  - `classId`: `string` (Ref: `classes/{classId}`)
  - `parentIds`: `Array<string>` (Ref: `parents/{parentId}`)
  - `healthNote`: `string` ("Fıstık Alerjisi var")
  - `avatar`: `string` ("Z")

### 5. `schedules` (Ders Programı Koleksiyonu)
- **Path:** `/schedules/{scheduleId}`
- **Alanlar:**
  - `scheduleId`: `string` ("sch_101")
  - `teacherId`: `string` (Ref: `teachers/{teacherId}`)
  - `classId`: `string` (Ref: `classes/{classId}`)
  - `className`: `string` ("4-A Sınıfı")
  - `courseName`: `string` ("Matematik")
  - `topicTitle`: `string` ("Kesirlerle İşlemler")
  - `dayIndex`: `int` (0: Pazartesi .. 4: Cuma)
  - `startTime`: `string` ("08:30")
  - `endTime`: `string` ("09:10")
  - `classroom`: `string` ("Derslik 102")
  - `status`: `string` ("completed" | "active" | "upcoming")

### 6. `attendances` (Yoklama Kayıtları Koleksiyonu)
- **Path:** `/attendances/{attendanceId}`
- **Alanlar:**
  - `attendanceId`: `string` ("att_20261124_4a")
  - `classId`: `string` (Ref: `classes/{classId}`)
  - `teacherId`: `string` (Ref: `teachers/{teacherId}`)
  - `courseName`: `string` ("Matematik")
  - `date`: `Timestamp`
  - `records`: `Array<Map>`
    - `studentId`: `string` (Ref: `students/{studentId}`)
    - `studentName`: `string` ("Ahmet Yılmaz")
    - `status`: `string` ("VAR" | "YOK" | "İZİNLİ")
  - `summary`: `Map`
    - `total`: `int` (24)
    - `present`: `int` (22)
    - `absent`: `int` (1)
    - `permitted`: `int` (1)
  - `notificationSent`: `bool` (true)

### 7. `homeworks` (Karatahta Ödev Panosu Koleksiyonu)
- **Path:** `/homeworks/{homeworkId}`
- **Alanlar:**
  - `homeworkId`: `string` ("hw_401")
  - `classId`: `string` (Ref: `classes/{classId}`)
  - `teacherId`: `string` (Ref: `teachers/{teacherId}`)
  - `courseName`: `string` ("Matematik")
  - `title`: `string` ("Sayfa 42 Problem Çözümü")
  - `description`: `string` ("Problem 1-5 tebeşir çözümleri inceleyin")
  - `dueDate`: `Timestamp`
  - `isCompleted`: `bool`

### 8. `class_feeds` (Sınıf Duyuru ve Çözümlü Soru Akışı Koleksiyonu)
- **Path:** `/class_feeds/{feedId}`
- **Alanlar:**
  - `feedId`: `string` ("feed_501")
  - `classId`: `string` (Ref: `classes/{classId}`)
  - `teacherId`: `string` (Ref: `teachers/{teacherId}`)
  - `type`: `string` ("announcement" | "homework_solution" | "event")
  - `title`: `string` ("Matematik Çözümlü Örnekler Yayınlandı")
  - `content`: `string` ("Bugünkü derste çözdüğümüz kesir problemleri ektedir.")
  - `imageUrl`: `string?`
  - `createdAt`: `Timestamp`

### 9. `competencies` (Kazanım ve İlerleme Takibi Koleksiyonu)
- **Path:** `/competencies/{competencyId}`
- **Alanlar:**
  - `competencyId`: `string` ("comp_601")
  - `studentId`: `string` (Ref: `students/{studentId}`)
  - `courseName`: `string` ("Matematik")
  - `completionPercentage`: `double` (80.0)
  - `topics`: `Array<Map>`
    - `topicName`: `string` ("Kesirlerle İşlemler")
    - `percentage`: `double` (80.0)
    - `needsSupport`: `bool` (true)
    - `teacherAdvice`: `string` ("Pay eşitleme konusuna evde tekrar edilmeli.")

### 10. `chats` & `messages` (Mesajlaşma Koleksiyonları)
- **`chats` Koleksiyonu Path:** `/chats/{chatId}`
  - `chatId`: `string` ("chat_teacher1_parent1")
  - `type`: `string` ("individual" | "class_group" | "announcement")
  - `participants`: `Array<string>` (Kullanıcı UID'leri `["uid_teacher_1", "uid_parent_1"]`)
  - `lastMessage`: `string` ("Yarınki gezi için muvafakatname getirmeyi unutmayın.")
  - `lastMessageTimestamp`: `Timestamp`
  - `unreadCount`: `Map<string, int>` (`{"uid_parent_1": 2}`)
- **`messages` Alt Koleksiyonu Path:** `/chats/{chatId}/messages/{messageId}`
  - `messageId`: `string`
  - `senderId`: `string`
  - `senderName`: `string` ("Canan Arslan")
  - `senderAvatar`: `string`
  - `text`: `string`
  - `timestamp`: `Timestamp`
  - `isTeacher`: `bool`

### 11. `notifications` (Bildirim Paneli Koleksiyonu)
- **Path:** `/notifications/{notificationId}`
- **Alanlar:**
  - `notificationId`: `string`
  - `recipientId`: `string` (Ref: `parents/{parentId}` veya `teachers/{teacherId}`)
  - `title`: `string` ("Anlık Devamsızlık Bildirimi")
  - `body`: `string` ("Öğrenciniz Zeynep Yılmaz 1. derse katılamadı.")
  - `type`: `string` ("attendance_alert" | "smart_bag" | "homework" | "message")
  - `isRead`: `bool` (false)
  - `createdAt`: `Timestamp`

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
