import 'dart:typed_data';
class UseAppModel {
  /// Android paket adı; uygulamayı benzersiz tanımlar.
  final String packageName;
  final String appName;
  /// Telefonda yüklü uygulamanın ikon baytları. İkon alınamazsa null olabilir.
  final Uint8List? appIcon;
  /// Son 7 günün günlük kullanım kayıtları.
  final List<DailyUsage> dailyUsage;
  /// Kullanıcının seçimi.
  final bool isSelected;
  UseAppModel({
    required this.packageName,
    required this.appName,
    this.appIcon,
    required this.dailyUsage,
    this.isSelected = false,
  });
  /// Son 7 günlük toplam kullanım.
  Duration get weeklyUsage => dailyUsage.fold(
    Duration.zero,
        (total, day) => total + day.duration,
  );
  /// En az bir günde 2 saatten fazla kullanılmış mı?
  bool get exceedsDailyLimit =>
      dailyUsage.any((day) => day.duration > const Duration(hours: 2));
}
class DailyUsage {
  final DateTime date;
  final Duration duration;
  const DailyUsage({
    required this.date,
    required this.duration,
  });
}