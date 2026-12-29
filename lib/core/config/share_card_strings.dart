/// Bilingual strings for sharing Hadiths as text or designed image cards.
class ShareCardStrings {
  ShareCardStrings._();

  static String shareSheetTitle(bool isArabic) =>
      isArabic ? 'مشاركة الحديث' : 'Share Hadith';

  static String shareAsText(bool isArabic) =>
      isArabic ? 'مشاركة كنص' : 'Share as Text';

  static String shareAsTextSubtitle(bool isArabic) =>
      isArabic ? 'إرسال النص مع اسم الكتاب ورقم الحديث' : 'Send plain text with source reference';

  static String shareAsCard(bool isArabic) =>
      isArabic ? 'مشاركة كبطاقة مصممة' : 'Share as Image Card';

  static String shareAsCardSubtitle(bool isArabic) =>
      isArabic ? 'صورة احترافية جاهزة للواتساب وإنستغرام' : 'Designed image ready for WhatsApp & Instagram';

  static String cardEditorTitle(bool isArabic) =>
      isArabic ? 'تصميم بطاقة الحديث' : 'Design Hadith Card';

  static String formatSquare(bool isArabic) =>
      isArabic ? 'مربع 1:1' : 'Square 1:1';

  static String formatStory(bool isArabic) =>
      isArabic ? 'ستوري 9:16' : 'Story 9:16';

  static String hideSanadToggle(bool isArabic) =>
      isArabic ? 'إخفاء السند في البطاقة' : 'Hide chain on card';

  static String shareCardButton(bool isArabic) =>
      isArabic ? 'مشاركة البطاقة' : 'Share Card';

  static String generatingCard(bool isArabic) =>
      isArabic ? 'جاري تجهيز البطاقة...' : 'Preparing card...';

  static String shareCardError(bool isArabic) =>
      isArabic ? 'تعذّر إنشاء البطاقة، حاول مرة أخرى' : 'Could not render card, please try again';

  static String appWatermark(bool isArabic) =>
      isArabic ? 'موسوعة الأحاديث' : 'Hadith Encyclopedia';

  static String templateOliveLight(bool isArabic) =>
      isArabic ? 'زيتي فاتح' : 'Olive Light';

  static String templateRoyalDark(bool isArabic) =>
      isArabic ? 'ليلي ملكي' : 'Royal Dark';

  static String templateParchment(bool isArabic) =>
      isArabic ? 'تراثي دافئ' : 'Parchment';

  static String templateEmerald(bool isArabic) =>
      isArabic ? 'زمردي داكن' : 'Emerald';

  static String fontSizeLabel(bool isArabic) =>
      isArabic ? 'حجم الخط في البطاقة' : 'Card Font Size';

  static String decreaseFontTooltip(bool isArabic) =>
      isArabic ? 'تصغير الخط' : 'Decrease font size';

  static String increaseFontTooltip(bool isArabic) =>
      isArabic ? 'تكبير الخط' : 'Increase font size';
}
