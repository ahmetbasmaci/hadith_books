/// Bilingual strings for interactive Gharib al-Hadith lexicon tooltips.
class GharibStrings {
  GharibStrings._();

  static String toggleTitle(bool isArabic) =>
      isArabic ? 'إبراز غريب الحديث' : 'Highlight Rare Words';

  static String toggleSubtitle(bool isArabic) => isArabic
      ? 'وضع خط منقط تحت المفردات الصعبة لعرض معناها عند اللمس'
      : 'Dotted underline on classical terms for instant tap-to-explain meanings';

  static String sheetBadge(bool isArabic) =>
      isArabic ? 'غريب الحديث' : 'Classical Lexicon';

  static String sourceLabel(bool isArabic) => isArabic
      ? 'المرجع: معاجم غريب الحديث (النهاية لابن الأثير)'
      : 'Source: Classical Hadith Lexicons (Al-Nihayah by Ibn al-Athir)';

  static String meaningLabelAr(bool isArabic) =>
      isArabic ? 'المعنى الميسّر' : 'Arabic Meaning';

  static String meaningLabelEn(bool isArabic) =>
      isArabic ? 'المعنى بالإنجليزية' : 'English Meaning';

  static String wordsInHadithLabel(bool isArabic) =>
      isArabic ? 'غريب الحديث' : 'Rare Words';

  static String tapHint(bool isArabic) =>
      isArabic ? 'اضغط على الكلمة للشرح' : 'Tap a word for meaning';
}
