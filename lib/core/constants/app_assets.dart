class AppAssets {
  AppAssets._();

  ///İmage
  static const String appLogo = "assets/images/app_logo.png";
  static const String appSplashLogo = "assets/images/app_splash_logo.png";
  static const String mostUsedApplicationDialogImage = "assets/images/most_used_application_dialog_image.png";
  static const String parentModeImage = "assets/images/parent_mode.png";
  static const String teacherModeImage = "assets/images/teacher_mode.png";
  static const String megaphoneImage = "assets/images/megaphone_image.png";
  static const String mockMuseumImage = "assets/images/mock_museum.png";
  static const String mockWeekMeetImage = "assets/images/mock_week_meet.png";
  static const String mockExamImage = "assets/images/mock_exame.png";
  static const String blackboardImage = "assets/images/blackboard_image.webp";
  static const String floatActionButton = "assets/images/float_action_buttom.webp";
  static const String noNotificationImage = "assets/images/no_notification_image.webp";
  static const String noMessageImage = "assets/images/no_message_image.webp";

  static const String deleteAccountDialogImage =
      "assets/images/delete_account_image.webp";
  static const String learnHeaderBarImage =
      "assets/images/learn_header_bar_image.webp";
  static const String mathsLessonImage =
      "assets/images/maths_lesson_image.webp";
  static const String turkishLessonImage =
      "assets/images/turkish_lesson_image.webp";
  static const String socialStudiesLessonImage =
      "assets/images/social_studies_lesson_image.webp";
  static const String religiousCultureLessonImage =
      "assets/images/religious_culture_lesson_image.webp";
  static const String defaultLessonImage =
      "assets/images/deafult_lesson_image.webp";
  static const String schoolImage1 = "assets/images/school_image1.jpg";
  static const String schoolImage2 = "assets/images/school_image2.jpg";
  static const String schoolImage3 = "assets/images/school_image3.jpg";
  static const String schoolImage4 = "assets/images/school_image4.jpg";
  static const String schoolImage5 = "assets/images/school_image5.jpg";
  static const String clockImage = "assets/images/clock_image.webp";
  static const String loadingAnimation = "assets/animations/loading.json";

  /// Ders ismine göre ilgili dersin görselini (asset) döndürür. Özelleştirilmiş görsel yoksa varsayılan görseli döndürür.
  static String getCourseImage(String courseName) {
    final name = courseName.toLowerCase();
    if (name.contains('matematik')) return mathsLessonImage;
    if (name.contains('türkçe') || name.contains('turkce')) {
      return turkishLessonImage;
    }
    if (name.contains('sosyal')) return socialStudiesLessonImage;
    if (name.contains('din')) return religiousCultureLessonImage;
    return defaultLessonImage;
  }

  /// iconlar
  static const String lalaText = "assets/icons/lala.svg";
  static const String cancelIcon = "assets/icons/cancel_icon.svg";
  static const String okIcon = "assets/icons/ok_icon.svg";
  static const String lockIcon = "assets/icons/lock_icon.svg";
  static const String mailIcon = "assets/icons/mail_icon.svg";
  static const String arrowBackIcon = "assets/icons/arrow_back_icon.svg";
  static const String appleIcon = "assets/icons/apple_icon.svg";
  static const String googleIcon = "assets/icons/google_icon.svg";
  static const String userIcon = "assets/icons/user_icon.svg";
  static const String classIcon = "assets/icons/class_icon.svg";
  static const String homeIcon = "assets/icons/home_icon.svg";
  static const String learnIcon = "assets/icons/learn_icon.svg";
  static const String messageIcon = "assets/icons/message_icon.svg";
  static const String profileIcon = "assets/icons/profile_icon.svg";
  static const String notificationIcon = "assets/icons/notification_icon.svg";
  static const String defaultUserIcon = "assets/icons/default_user_icon.svg";
  static const String editIcon = "assets/icons/edit_icon.svg";
  static const String sendIcon = "assets/icons/send_icon.svg";
  static const String searchIcon = "assets/icons/search_icon.svg";
  static const String nightIcon = "assets/icons/night_icon.svg";
  static const String reminderBellIcon = "assets/icons/reminder_bell_icon.svg";
  static const String schoolBagIcon = "assets/icons/school_bag_icon.svg";
  static const String userCheckIcon = "assets/icons/user_check.svg";
  static const String questionMarkIcon = "assets/icons/question_mark_icon.svg";
  static const String securityIcon = "assets/icons/security_icon.svg";
  static const String versionIcon = "assets/icons/version_icon.svg";
  static const String likeDefaultIcon = "assets/icons/like_default_icon.svg";
  static const String likeSelectedIcon = "assets/icons/like_selected_icon.svg";
  static const String commentIcon = "assets/icons/comment_icon.svg";
  static const String starIcon = "assets/icons/star_icon.svg";
  static const String starEmptyIcon = "assets/icons/star_empty_icon.svg";
  static const String chestClosedIcon = "assets/icons/chest_closed_icon.svg";
  static const String chestOpenIcon = "assets/icons/chest_open_icon.svg";
}
