/// Bilingual strings for the redesigned Home Screen, daily hadith, reading goal,
/// and categorized book library. Keeps all user-facing copy out of widgets.
class HomeStrings {
  HomeStrings._();

  static String searchPlaceholder(bool isArabic) =>
      isArabic ? 'ابحث في +46,000 حديث نبوي...' : 'Search 46,000+ Prophetic Hadiths...';

  static String searchHintShort(bool isArabic) =>
      isArabic ? 'بحث فوري' : 'Instant';

  static String continueReadingTitle(bool isArabic) =>
      isArabic ? 'أكمل القراءة' : 'Continue Reading';

  static String continueReadingAction(bool isArabic) =>
      isArabic ? 'متابعة' : 'Resume';

  static String hadithNumberLabel(int id, bool isArabic) =>
      isArabic ? 'حديث رقم $id' : 'Hadith #$id';

  static String dailyHadithTitle(bool isArabic) =>
      isArabic ? 'حديث اليوم' : 'Daily Hadith';

  static String dailyHadithOpen(bool isArabic) =>
      isArabic ? 'قراءة الحديث' : 'Read Hadith';

  static String dailyHadithShareCard(bool isArabic) =>
      isArabic ? 'بطاقة مشاركة' : 'Share Card';

  static String dailyHadithAnother(bool isArabic) =>
      isArabic ? 'حديث آخر' : 'Another';

  static String dailyGoalTitle(bool isArabic) =>
      isArabic ? 'وِرد اليوم' : 'Daily Reading Goal';

  static String dailyGoalProgress(int read, int target, bool isArabic) =>
      isArabic ? '$read من $target أحاديث' : '$read / $target hadiths';

  static String dailyGoalCompleted(bool isArabic) =>
      isArabic ? 'أتممت وِرد اليوم ما شاء الله' : 'Daily goal completed!';

  static String streakDays(int days, bool isArabic) =>
      isArabic ? '$days ${days == 1 ? 'يوم' : 'أيام'}' : '$days ${days == 1 ? 'day' : 'days'}';

  static String dailyGoalSettingTitle(bool isArabic) =>
      isArabic ? 'الهدف اليومي للقراءة' : 'Daily Reading Goal';

  static String dailyGoalSettingSubtitle(int target, bool isArabic) =>
      isArabic ? '$target أحاديث يومياً' : '$target hadiths per day';

  static String dailyGoalOption(int count, bool isArabic) =>
      isArabic ? '$count أحاديث' : '$count hadiths';

  static String chaptersShort(int count, bool isArabic) =>
      isArabic ? '$count باب' : '$count ch.';

  static String hadithsShort(int count, bool isArabic) =>
      isArabic ? '$count حديث' : '$count hadiths';

  static String booksCountBadge(int count, bool isArabic) =>
      isArabic ? '$count كتب' : '$count books';

  // Categorized book library sections
  static String categorySahihayn(bool isArabic) =>
      isArabic ? 'الصحيحان' : 'The Two Sahihs';

  static String categorySunan(bool isArabic) =>
      isArabic ? 'السنن الأربعة' : 'The Four Sunan';

  static String categoryMusnads(bool isArabic) =>
      isArabic ? 'الموطأ والمسانيد' : 'Muwatta & Musnads';

  static String categoryVirtues(bool isArabic) =>
      isArabic ? 'كتب الرقائق والآداب والأربعونيات' : 'Virtues, Manners & Forties';

  static String splashSubtitle(bool isArabic) =>
      isArabic ? '15 كتاباً من أمهات كتب السنة والشروح' : '15 Authentic Hadith Books & Commentaries';
}
