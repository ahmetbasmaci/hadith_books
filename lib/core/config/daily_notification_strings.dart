/// Bilingual strings for optional Daily Hadith Notifications and Home Screen Widget.
class DailyNotificationStrings {
  DailyNotificationStrings._();

  static String settingsTitle(bool isArabic) =>
      isArabic ? 'إشعار الحديث اليومي' : 'Daily Hadith Reminder';

  static String settingsSubtitle(bool isArabic) =>
      isArabic
          ? 'تذكير يومي هادئ بحديث نبوي مختار'
          : 'A calm daily reminder with a curated hadith';

  static String timeLabel(bool isArabic) =>
      isArabic ? 'وقت الإشعار' : 'Reminder Time';

  static String permissionDenied(bool isArabic) =>
      isArabic
          ? 'الرجاء السماح بالإشعارات من إعدادات الجهاز لتفعيل التذكير اليومي'
          : 'Please allow notifications in device settings to enable daily reminders';

  static String enabledToast(String timeText, bool isArabic) =>
      isArabic ? 'تم تفعيل إشعار الحديث اليومي الساعة $timeText' : 'Daily hadith reminder set for $timeText';

  static String disabledToast(bool isArabic) =>
      isArabic ? 'تم إيقاف إشعار الحديث اليومي' : 'Daily hadith reminder turned off';

  static String channelName(bool isArabic) =>
      isArabic ? 'حديث اليوم' : 'Daily Hadith';

  static String channelDescription(bool isArabic) =>
      isArabic ? 'إشعار يومي اختياري يعرض حديثاً نبوياً مختاراً' : 'Optional daily notification with a curated hadith';

  static String notificationTitle(String bookName, bool isArabic) =>
      isArabic ? 'حديث اليوم • $bookName' : 'Daily Hadith • $bookName';

  static String widgetDefaultTitle(bool isArabic) =>
      isArabic ? 'حديث اليوم' : 'Daily Hadith';
}
