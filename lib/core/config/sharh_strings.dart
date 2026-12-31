/// Bilingual strings for the Hadith Commentaries (Sharh) Manager screen.
class SharhStrings {
  SharhStrings._();

  static String pageTitle(bool isArabic) =>
      isArabic ? 'مكتبة كتب الشروح' : 'Hadith Commentaries';

  static String clearAll(bool isArabic) =>
      isArabic ? 'حذف الكل' : 'Clear All';

  static String deleteTitle(bool isArabic) =>
      isArabic ? 'حذف الشرح' : 'Delete Commentary';

  static String deleteMessage(String title, bool isArabic) => isArabic
      ? 'هل تريد حذف "$title" من الجهاز؟ يمكنك إعادة تحميله في أي وقت.'
      : 'Delete "$title" from this device? You can download it again anytime.';

  static String deleteBtn(bool isArabic) => isArabic ? 'حذف' : 'Delete';

  static String deletedToast(bool isArabic) =>
      isArabic ? 'تم حذف الشرح وتوفير المساحة' : 'Commentary deleted';

  static String deleteAllTitle(bool isArabic) =>
      isArabic ? 'حذف جميع الشروح' : 'Delete All Commentaries';

  static String deleteAllMessage(bool isArabic) => isArabic
      ? 'سيتم حذف جميع كتب الشروح المحمّلة من جهازك لتوفير المساحة.'
      : 'All downloaded commentary books will be removed to free up space.';

  static String deleteAllBtn(bool isArabic) =>
      isArabic ? 'حذف الكل' : 'Delete All';

  static String deletedAllToast(bool isArabic) =>
      isArabic ? 'تم حذف جميع الشروح بنجاح' : 'All commentaries deleted';

  static String downloadedToast(String title, bool isArabic) =>
      isArabic ? 'تم تحميل "$title" بنجاح' : 'Downloaded "$title"';

  static String downloadFailedToast(bool isArabic) => isArabic
      ? 'تعذّر التحميل، تأكد من الاتصال بالإنترنت وحاول مجدداً'
      : 'Download failed. Check your internet connection and try again.';

  static String bannerTitle(bool isArabic) =>
      isArabic ? 'شروح الأحاديث المعتمدة' : 'Classical Hadith Commentaries';

  static String bannerSubtitle(bool isArabic) => isArabic
      ? 'نزّل الشرح مرة واحدة وتصفّحه بدون إنترنت'
      : 'Download once and read offline anytime';

  static String downloadedStat(bool isArabic) =>
      isArabic ? 'المحمّل' : 'Downloaded';

  static String storageStat(bool isArabic) =>
      isArabic ? 'المساحة' : 'Storage';

  static String savedBadge(bool isArabic) =>
      isArabic ? 'محمّل' : 'Saved';

  static String indexingStatus(bool isArabic) =>
      isArabic ? 'جاري فهرسة الشرح وحفظه محلياً...' : 'Indexing commentary locally...';

  static String downloadingStatus(int pct, bool isArabic) =>
      isArabic ? 'جاري التحميل... $pct%' : 'Downloading... $pct%';

  static String cancelBtn(bool isArabic) =>
      isArabic ? 'إلغاء' : 'Cancel';

  static String entriesCount(int count, bool isArabic) =>
      isArabic ? '$count شرح حديث' : '$count entries';

  static String downloadBtn(bool isArabic) =>
      isArabic ? 'تحميل' : 'Download';
}
