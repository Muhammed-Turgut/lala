enum AppError {
  // ── Auth ──────────────────────────────
  emailAlreadyInUse,
  authProviderDisabled,
  invalidCredential,
  weakPassword,
  userNotFound,
  userDisabled,
  tooManyRequests,
  invalidEmail,
  sessionExpired,
  notAuthenticated,
  requiresRecentLogin,
  playServicesUnavailable,
  accountExistsWithDifferentCredential,
  notParentAccount,
  notTeacherAccount,

  // ── Network ───────────────────────────
  noInternetConnection,
  requestTimeout,
  serverError,
  serviceUnavailable,

  // ── Firestore ─────────────────────────
  documentNotFound,
  permissionDenied,
  dataParseError,
  writeFailed,

  // ── Storage ───────────────────────────
  uploadFailed,
  fileTooLarge,
  invalidFileType,
  downloadFailed,

  //location için
  locationServiceDisabled,
  locationPermissionDenied,
  locationPermissionPermanentlyDenied,

  // ── Validation ────────────────────────
  requiredField,
  invalidPhoneNumber,
  passwordMismatch,
  invalidInput,
  starterAlreadyPlaced,

  // ── General ───────────────────────────
  unknown,
  operationCancelled,
  notImplemented,
}

extension AppErrorExtension on AppError {
  String get localizedMessage {
    switch (this) {
      case AppError.emailAlreadyInUse:
        return 'Bu e-posta adresi zaten kullanımda.';
      case AppError.authProviderDisabled:
        return 'Firebase Console’da e-posta/şifre ile girişi etkinleştirin.';
      case AppError.invalidCredential:
        return 'E-posta veya şifre hatalı.';
      case AppError.weakPassword:
        return 'Şifre en az 6 karakter olmalıdır.';
      case AppError.userNotFound:
        return 'Bu e-posta ile kayıtlı hesap bulunamadı.';
      case AppError.userDisabled:
        return 'Bu hesap devre dışı bırakılmış.';
      case AppError.tooManyRequests:
        return 'Çok fazla deneme. Lütfen bekleyin.';
      case AppError.invalidEmail:
        return 'Geçersiz e-posta adresi.';
      case AppError.sessionExpired:
        return 'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.';
      case AppError.notAuthenticated:
        return 'Bu işlem için giriş yapmanız gerekiyor.';
      case AppError.noInternetConnection:
        return 'İnternet bağlantınızı kontrol edin.';
      case AppError.requiresRecentLogin:
        return 'Bu işlem güvenlik gerektirir. Lütfen tekrar giriş yapın.';
      case AppError.playServicesUnavailable:
        return 'Google Play Hizmetleri bu cihazda yok. E-posta ile giriş yapın.';
      case AppError.accountExistsWithDifferentCredential:
        return 'Bu e-posta e-posta/şifre ile kayıtlı. Önce o şekilde giriş yapın.';
      case AppError.notParentAccount:
        return 'Bu hesap bir veli profiline bağlı değil.';
      case AppError.notTeacherAccount:
        return 'Bu hesap bir öğretmen profiline bağlı değil.';
      case AppError.requestTimeout:
        return 'İstek zaman aşımına uğradı. Bağlantınızı kontrol edip tekrar deneyin.';
      case AppError.serverError:
        return 'Sunucu hatası oluştu. Lütfen daha sonra deneyin.';
      case AppError.serviceUnavailable:
        return 'Servis şu anda kullanılamıyor.';
      case AppError.documentNotFound:
        return 'İstenen veri bulunamadı.';
      case AppError.permissionDenied:
        return 'Bu veri için erişim izniniz yok. Firebase güvenlik kurallarını kontrol edin.';
      case AppError.dataParseError:
        return 'Veri işlenirken hata oluştu.';
      case AppError.locationServiceDisabled:
        return 'Konum servisi kapalı. Lütfen açın.';
      case AppError.locationPermissionDenied:
        return 'Konum izni reddedildi.';
      case AppError.locationPermissionPermanentlyDenied:
        return 'Konum izni kalıcı olarak reddedildi. Ayarlardan açın.';
      case AppError.writeFailed:
        return 'Veri kaydedilemedi. Tekrar deneyin.';
      case AppError.uploadFailed:
        return 'Fotoğraf yüklenemedi. Firebase Console > Storage > Rules yayınla, sonra tekrar dene.';
      case AppError.fileTooLarge:
        return 'Dosya boyutu çok büyük.';
      case AppError.invalidFileType:
        return 'Geçersiz dosya türü.';
      case AppError.downloadFailed:
        return 'Dosya indirilemedi. Tekrar deneyin.';
      case AppError.requiredField:
        return 'Lütfen tüm zorunlu alanları doldurun.';
      case AppError.invalidPhoneNumber:
        return 'Geçersiz telefon numarası.';
      case AppError.passwordMismatch:
        return 'Şifreler eşleşmiyor.';
      case AppError.invalidInput:
        return 'Geçersiz giriş. Lütfen bilgilerinizi kontrol edin.';
      case AppError.starterAlreadyPlaced:
        return 'Başlangıç alanın zaten oluşturulmuş.';
      case AppError.unknown:
        return 'Beklenmedik bir hata oluştu.';
      case AppError.operationCancelled:
        return 'İşlem iptal edildi.';
      case AppError.notImplemented:
        return 'Bu özellik henüz kullanılamıyor.';
    }
  }

  bool get isUserFacing {
    switch (this) {
      case AppError.notImplemented:
      case AppError.dataParseError:
        return false;
      default:
        return true;
    }
  }
}
