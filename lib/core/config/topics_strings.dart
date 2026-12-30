/// Bilingual strings for the Thematic Topic Explorer («الشجرة الموضوعية الشاملة»).
class TopicsStrings {
  TopicsStrings._();

  static String entryTitle(bool isArabic) =>
      isArabic ? 'تصفح بالموضوعات' : 'Browse by Topics';

  static String entrySubtitle(bool isArabic) => isArabic
      ? 'الشجرة الموضوعية لأصح الأحاديث'
      : 'Curated authentic hadiths by theme';

  static String pageTitle(bool isArabic) =>
      isArabic ? 'الشجرة الموضوعية' : 'Topic Explorer';

  static String pageBannerTitle(bool isArabic) =>
      isArabic ? 'مختارات موثّقة من صحيح السنة' : 'Verified Selections from the Sunnah';

  static String pageBannerSubtitle(bool isArabic) => isArabic
      ? 'أحاديث صحيحة وحسنة مصنفة حسب الموضوعات لتسهيل الوصول والتدبر.'
      : 'Authentic and Hasan narrations curated by life and faith themes.';

  static String hadithCountBadge(int count, bool isArabic) =>
      isArabic ? '$count حديثاً موثّقاً' : '$count verified hadiths';

  static String emptyState(bool isArabic) =>
      isArabic ? 'لا توجد أحاديث لهذا الموضوع حالياً.' : 'No hadiths available for this topic yet.';

  static String loadError(bool isArabic) =>
      isArabic ? 'تعذّر تحميل الموضوعات، حاول مرة أخرى.' : 'Could not load topics. Please try again.';

  static String openInBook(bool isArabic) =>
      isArabic ? 'قراءة في سياق الكتاب والباب' : 'Open in Book Context';
}
