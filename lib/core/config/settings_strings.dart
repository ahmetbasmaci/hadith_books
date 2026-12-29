/// Bilingual strings for the categorized Settings hub and its nested sub-pages.
class SettingsStrings {
  SettingsStrings._();

  // Hub categories
  static String appearanceTitle(bool isArabic) =>
      isArabic ? 'المظهر واللغة والخط' : 'Appearance, Language & Font';

  static String appearanceSubtitle(bool isArabic) => isArabic
      ? 'اللغة، الوضع الفاتح والداكن، نوع الخط وحجمه مع معاينة'
      : 'Language, light/dark mode, font style & live preview';

  static String readingTitle(bool isArabic) =>
      isArabic ? 'تجربة القراءة والعرض' : 'Reading & Display';

  static String readingSubtitle(bool isArabic) => isArabic
      ? 'إخفاء السند، تلوين قول النبي ﷺ، وطريقة عرض الأحاديث'
      : 'Chain visibility, speech coloring & layout mode';

  static String scholarlyTitle(bool isArabic) =>
      isArabic ? 'المصادر العلمية والشروح' : 'Scholarly Sources & Commentaries';

  static String scholarlySubtitle(bool isArabic) => isArabic
      ? 'مكتبة كتب الشروح وآلية الحكم على الأحاديث والمراجع'
      : 'Commentary books library & hadith grading methodology';

  static String notificationsTitle(bool isArabic) =>
      isArabic ? 'التنبيهات اليومية' : 'Daily Notifications';

  static String notificationsSubtitle(bool isArabic) => isArabic
      ? 'تذكير يومي بحديث نبوي وتحديد وقت الإشعار'
      : 'Daily hadith reminder & scheduled time';

  // Sub-pages
  static String sharhLibraryTitle(bool isArabic) =>
      isArabic ? 'مكتبة كتب الشروح' : 'Hadith Commentaries';

  static String sharhLibrarySubtitle(int downloaded, int total, bool isArabic) => isArabic
      ? 'المحمّل: $downloaded من $total  •  تحميل وحذف الشروح'
      : 'Downloaded: $downloaded/$total  •  Download or remove';

  static String widgetInfoTitle(bool isArabic) =>
      isArabic ? 'ودجت الشاشة الرئيسية' : 'Home Screen Widget';

  static String widgetInfoSubtitle(bool isArabic) => isArabic
      ? 'يتجدد حديث اليوم تلقائياً في ودجت الشاشة الرئيسية كل يوم.'
      : "Today's hadith refreshes automatically on your home screen widget every day.";

  static String privacyPolicyTitle(bool isArabic) =>
      isArabic ? 'سياسة الخصوصية' : 'Privacy Policy';

  static String privacyPolicySubtitle(bool isArabic) =>
      isArabic ? 'الاطلاع على سياسة الخصوصية للتطبيق' : 'View the app privacy policy';
}
