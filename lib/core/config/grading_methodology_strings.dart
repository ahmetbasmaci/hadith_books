/// Bilingual strings for the Hadith Grading Methodology & References page
/// and the per-hadith grade details bottom sheet.
class GradingMethodologyStrings {
  GradingMethodologyStrings._();

  static String pageTitle(bool isArabic) =>
      isArabic ? 'آلية الحكم على الأحاديث' : 'Hadith Grading Methodology';

  static String entryTitle(bool isArabic) =>
      isArabic ? 'آلية الحكم على الأحاديث والمراجع' : 'Grading Methodology & References';

  static String entrySubtitle(bool isArabic) => isArabic
      ? 'المنهج المعتمد والكتاب المرجعي لكل كتاب من كتب الموسوعة'
      : 'Scholarly methodology & reference book for each of the 15 collections';

  static String popupMenuTitle(bool isArabic) =>
      isArabic ? 'آلية الحكم على الأحاديث' : 'Hadith Grading Methodology';

  // Hero card
  static String heroTitle(bool isArabic) => isArabic
      ? 'منهجية الحكم على الأحاديث في التطبيق'
      : 'How Hadiths Are Graded in This App';

  static String heroSubtitle(bool isArabic) => isArabic
      ? 'التزام تام بمنهج أهل السنة والجماعة والمحققين المعتمدين'
      : 'Strictly grounded in mainstream Sunni hadith scholarship';

  static String heroDescription(bool isArabic) => isArabic
      ? 'يعتمد التطبيق في إظهار درجات الأحاديث حصرياً على منهج أهل السنة والجماعة والمحققين المعتمدين من علماء الأزهر والشام، مع استبعاد تام لأي تصحيحات أو تضعيفات غير معتمدة. ولا يخترع التطبيق أي حكم من عنده؛ بل يعرض فقط ما ثبت في المراجع الموثقة أو في نص الكتاب الأصلي.'
      : 'This app displays hadith gradings strictly based on mainstream Sunni scholarship and respected editors from traditional institutions, excluding non-mainstream rulings. It never invents grades — it only shows rulings verified in documented editions or explicitly stated inside the original book.';

  static String step1Title(bool isArabic) =>
      isArabic ? 'الصحيحان (البخاري ومسلم)' : 'The Two Sahihs (Bukhari & Muslim)';

  static String step1Body(bool isArabic) => isArabic
      ? 'أحاديثهما المسندة المرفوعة صحيحة بالإجماع وتلقتها الأمة بالقبول، فلا تحتاج لحكم خارجي.'
      : 'Their connected prophetic narrations are universally accepted as Sahih and need no external grading.';

  static String step2Title(bool isArabic) =>
      isArabic ? 'السنن الأربعة (قاعدة التحقيق المدمجة)' : 'The Four Sunan (Offline Verified Database)';

  static String step2Body(bool isArabic) => isArabic
      ? 'قاعدة بيانات مدمجة تعمل دون إنترنت تضم أكثر من 19,041 حكماً حصرياً لعلماء ومحققين معتمدين.'
      : 'An offline built-in database holding over 19,041 rulings exclusively from approved classical and modern editors.';

  static String step3Title(bool isArabic) =>
      isArabic ? 'تخريج وأحكام المؤلفين المضمّنة' : 'Author Rulings Embedded in Text';

  static String step3Body(bool isArabic) => isArabic
      ? 'في كتب مثل رياض الصالحين وبلوغ المرام والأربعين النووية، يُستخلص حكم المؤلف نفسه المذكور داخل نص الحديث.'
      : 'For books like Riyad as-Salihin, Bulugh al-Maram, and Nawawi 40, the author’s own ruling inside the text is extracted.';

  // Grade legend
  static String legendTitle(bool isArabic) =>
      isArabic ? 'دلالات درجات الأحاديث' : 'Grade Badge Legend';

  static String legendSahihTitle(bool isArabic) =>
      isArabic ? 'صحيح / متفق عليه' : 'Sahih / Agreed Upon';

  static String legendSahihDesc(bool isArabic) => isArabic
      ? 'ما اتصل سنده بنقل العدل الضابط عن مثله من غير شذوذ ولا علة، و«متفق عليه» ما رواه البخاري ومسلم.'
      : 'An authentic narration meeting all conditions of reliability. "Agreed Upon" means recorded by both Bukhari and Muslim.';

  static String legendHasanTitle(bool isArabic) =>
      isArabic ? 'حسن / حسن صحيح' : 'Hasan / Hasan Sahih';

  static String legendHasanDesc(bool isArabic) => isArabic
      ? 'حديث مقبول محتج به خفّ ضبط راويه قليلاً عن رتبة الصحيح، ويجمع الإمام الترمذي أحياناً بين الحسن والصحيح.'
      : 'A sound, accepted narration with slightly lower memory precision than Sahih; Imam at-Tirmidhi often pairs Hasan & Sahih.';

  static String legendDaifTitle(bool isArabic) =>
      isArabic ? 'ضعيف / ضعيف جداً' : "Da'if / Very Weak";

  static String legendDaifDesc(bool isArabic) => isArabic
      ? 'ما فقد شرطاً من شروط القبول في السند أو المتن، ويُبيّن للمستخدم للأمانة العلمية وفق رأي المحقق المعتمد.'
      : 'A narration missing one or more acceptance criteria, shown transparently according to the cited editor.';

  static String legendOtherTitle(bool isArabic) =>
      isArabic ? 'موقوف / موضوع' : 'Mawquf / Fabricated';

  static String legendOtherDesc(bool isArabic) => isArabic
      ? '«الموقوف» ما أُضيف إلى الصحابي قولاً أو فعلاً، و«الموضوع» ما نُسب إلى النبي ﷺ كذباً وزوراً.'
      : '"Mawquf" is attributed to a Companion; "Fabricated" is falsely attributed to the Prophet ﷺ.';

  // Per-book catalog
  static String catalogSectionTitle(bool isArabic) =>
      isArabic ? 'المراجع المعتمدة لكل كتاب (15 كتاباً)' : 'Reference Books for All 15 Collections';

  static String currentBookSpotlightTitle(bool isArabic) =>
      isArabic ? 'المرجع المعتمد لهذا الكتاب' : 'Reference for This Book';

  static String currentBookBadge(bool isArabic) =>
      isArabic ? 'الكتاب الحالي' : 'Current Book';

  static String referenceBookLabel(bool isArabic) =>
      isArabic ? 'الكتاب المعتمد:' : 'Reference Edition:';

  static String gradedCountBadge(int count, bool isArabic) =>
      isArabic ? '$count حديثاً' : '$count hadiths';

  // Source categories & pills
  static String categorySahihayn(bool isArabic) =>
      isArabic ? 'الصحيحان' : 'The Two Sahihs';

  static String categoryVerifiedOffline(bool isArabic) =>
      isArabic ? 'السنن الأربعة — قاعدة التحقيق المدمجة' : 'The Four Sunan — Offline Verified Database';

  static String categoryEmbedded(bool isArabic) =>
      isArabic ? 'كتب بأحكام مؤلفيها المضمّنة' : 'Books with Embedded Author Rulings';

  static String categoryOriginalOnly(bool isArabic) =>
      isArabic ? 'كتب تُعرض بنصها الأصلي دون حكم خارجي' : 'Books Displayed Without External Rulings';

  static String pillSahihayn(bool isArabic) =>
      isArabic ? 'صحيح بالإجماع' : 'Universally Sahih';

  static String pillVerifiedOffline(bool isArabic) =>
      isArabic ? 'تحقيق مدمج' : 'Verified Offline';

  static String pillEmbedded(bool isArabic) =>
      isArabic ? 'حكم المؤلف' : 'In-Text Ruling';

  static String pillOriginalOnly(bool isArabic) =>
      isArabic ? 'النص الأصلي' : 'Original Text';

  // Grade details bottom sheet
  static String sheetTitle(bool isArabic) =>
      isArabic ? 'تفاصيل الحكم على الحديث' : 'Hadith Grade Details';

  static String sheetGradeLabel(bool isArabic) =>
      isArabic ? 'الحكم' : 'Grade';

  static String sheetScholarLabel(bool isArabic) =>
      isArabic ? 'المحقّق / المصدر' : 'Scholar / Source';

  static String sheetReferenceLabel(bool isArabic) =>
      isArabic ? 'الكتاب المرجعي المعتمد' : 'Reference Edition';

  static String sheetOpenMethodologyCta(bool isArabic) =>
      isArabic ? 'عرض آلية الحكم وجميع المراجع' : 'View Full Methodology & References';
}
