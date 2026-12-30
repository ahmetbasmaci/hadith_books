/// Bilingual strings for Backup, Restore & Study Notes Export.
class BackupStrings {
  BackupStrings._();

  static String settingsTitle(bool isArabic) =>
      isArabic ? 'النسخ الاحتياطي وتصدير الفوائد' : 'Backup & Study Export';

  static String settingsSubtitle(bool isArabic) => isArabic
      ? 'تصدير واستعادة المفضلة والمجلدات والملاحظات'
      : 'Export or restore favorites, folders & notes';

  static String sheetTitle(bool isArabic) =>
      isArabic ? 'النسخ الاحتياطي والتصدير' : 'Backup & Restore';

  static String sheetSubtitle(bool isArabic) => isArabic
      ? 'احفظ مجلدات المفضلة وملاحظاتك الشخصية أو استعدها في أي جهاز بأمان.'
      : 'Safely back up or restore your favorite folders and personal notes on any device.';

  static String exportJsonTitle(bool isArabic) =>
      isArabic ? 'تصدير نسخة احتياطية (JSON)' : 'Export Backup (JSON)';

  static String exportJsonSubtitle(bool isArabic) => isArabic
      ? 'يحفظ جميع المجلدات والمفضلة والملاحظات في ملف قابل للمشاركة.'
      : 'Saves all folders, favorites, and notes into a shareable JSON file.';

  static String importJsonTitle(bool isArabic) =>
      isArabic ? 'استعادة من نسخة احتياطية (JSON)' : 'Restore from Backup (JSON)';

  static String importJsonSubtitle(bool isArabic) => isArabic
      ? 'ألصق محتوى ملف النسخة الاحتياطية لمعاينة البيانات قبل الدمج.'
      : 'Paste backup JSON content to preview counts before merging.';

  static String exportNotesTextTitle(bool isArabic) =>
      isArabic ? 'تصدير ملاحظاتي وفوائدي كنص' : 'Export Notes as Study Text';

  static String exportNotesTextSubtitle(bool isArabic) => isArabic
      ? 'تجميع كل فوائدك الشخصية منسقة مع أرقام الأحاديث ومصادرها.'
      : 'Formats all your notes cleanly with book references and numbers.';

  static String pasteHint(bool isArabic) =>
      isArabic ? 'ألصق هنا محتوى ملف النسخة الاحتياطية JSON...' : 'Paste your JSON backup content here...';

  static String previewButton(bool isArabic) =>
      isArabic ? 'معاينة النسخة' : 'Preview Backup';

  static String confirmMergeButton(bool isArabic) =>
      isArabic ? 'دمج واستعادة الآن' : 'Merge & Restore Now';

  static String cancelButton(bool isArabic) =>
      isArabic ? 'إلغاء' : 'Cancel';

  static String invalidJsonError(bool isArabic) => isArabic
      ? 'صيغة النسخة الاحتياطية غير صالحة، تأكد من نسخ الملف كاملاً.'
      : 'Invalid backup JSON format. Please make sure the entire backup was copied.';

  static String previewSummary(int folders, int favorites, int notes, bool isArabic) => isArabic
      ? 'تحتوي النسخة على: $folders مجلدات • $favorites مفضلة • $notes ملاحظات'
      : 'Backup contains: $folders folders • $favorites favorites • $notes notes';

  static String importSuccess(bool isArabic) =>
      isArabic ? 'تمت استعادة ودمج بياناتك بنجاح' : 'Your data has been restored and merged successfully';

  static String noNotesToExport(bool isArabic) =>
      isArabic ? 'لا توجد ملاحظات شخصية لتصديرها حالياً' : 'You have no personal notes to export yet';

  static String exportError(bool isArabic) =>
      isArabic ? 'تعذّر إتمام التصدير، حاول مجدداً' : 'Export failed. Please try again.';

  static String studyDocHeader(bool isArabic) =>
      isArabic ? 'فوائدي وملاحظاتي من موسوعة الأحاديث' : 'My Notes from Hadith Encyclopedia';
}
