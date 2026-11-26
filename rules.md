# Lala Proje Kuralları ve Geliştirme Standartları (Rules.md)

//sk-8641967b94f34c2893dbf6634da278d4 deepseek apikey

Bu dosya, **Lala** projesine yeni kod eklerken veya mevcut kodları düzenlerken **kesinlikle uyulması gereken** mimari, kodlama ve tasarım kurallarını tanımlar. Yapay zeka asistanı bu kuralları her kod incelemesinde ve üretiminde rehber alacaktır.

---

## 1. Mimari (Architecture)
- Projede **MVVM (Model-View-ViewModel)** mimari deseni uygulanır.
- İş mantığı ve state yönetimi ViewModel'ler ve Service/Repository katmanları üzerinden yürütülür; UI katmanı doğrudan veri kaynaklarına bağlanmaz.
- Hibrit Mimari: Veli ve öğretmen akışları `features/parent` ve `features/teacher` altında ayrı ayrı yönetilir.

## 2. Tasarımsal / UI/UX (Design)
- **Ortak Bileşenleri Kullanma Zorunluluğu:** UI geliştirirken `lib/presentation/widgets/` altında (özellikle `widgets/common/` klasöründe) yer alan ortak materyaller ve bileşenler (`CustomButton`, `CustomTextField`, `CommonMessageBar` vb.) mutlaka incelenmeli ve kullanılmalıdır. Asla ham Flutter widget'larıyla (örn. `ElevatedButton`, `TextField`) sıfırdan özel bileşen üretilmemelidir.
- **Renk ve Palet Kullanımı:** Renkler kesinlikle projenin renk sınıfından (**`AppColors`**) alınmalıdır. Asla kafaya göre rastgele veya hardcoded renkler (`Colors.red`, `Color(0xFF...)` vb., standart siyah/beyaz/şeffaf hariç) kullanılmamalıdır.
- **Asset ve Font Kullanımı:** Tasarım kısmında herhangi bir ikon, resim veya yazı tipi (font ailesi) kelimesi/ailesi kullanıldığında kesinlikle `assets/` klasöründekiler kullanılmalıdır (Sora fontu, SVG ikonlar vb.).
- **Eksik Asset Durumu:** İhtiyaç duyulan bir ikon, resim veya font `assets/` içinde mevcut değilse, asla uydurma veya dışarıdan rastgele kaynak çekilmemeli; kullanıcıdan açıkça talep edilmelidir (Örn: *"Şu şu ikonlara/resimlere ihtiyacım var, bana sağla"*).

## 3. State Yönetimi ve Servis Katmanı
- State yönetimi için **Provider** ve `ChangeNotifier` / `ViewModel` deseni kullanılmalıdır.
- Veri erişimi (Firestore, Firebase Auth) `data/services/` ve `data/repositories/` katmanlarında tutulmalıdır.

## 4. Hata Yönetimi ve Geri Bildirim
- Hatalar `AppException` ve `AppError` yapıları üzerinden yönetilmelidir.
- Kullanıcıya hata veya bilgi mesajı gösterirken `CommonMessageBar.showError(context, message)` ortak bileşeni kullanılmalıdır.

## 5. Test ve Doğrulama
- Yapılan her değişiklikten sonra `flutter test` komutunu çalıştırarak tüm birim ve widget testlerinin geçtiğini doğrulayın.

## 6. Kullanıcı Düzenlemelerine Saygı ve Takip
- Kullanıcı kod üzerinde kendi düzenlemelerini yaptığında, asistan kesinlikle kullanıcının bıraktığı en son güncel durumu (`IDE Context` ve dosyanın güncel hali) esas almalıdır.
- Asistan hiçbir zaman kullanıcının yaptığı değişiklikleri ezmemeli, geri almamalı veya kendi eski kod durumuna dönmemelidir; daima kullanıcının en son güncellediği satırlardan ve tasarımdan devam etmelidir.
