/// Bilingual strings for scholarly reading features:
/// Hadith authenticity grades, Sanad hide/show, colorizing, and live typography preview.
class ReadingStrings {
  ReadingStrings._();

  static String hideSanad(bool isArabic) =>
      isArabic ? 'إخفاء السند' : 'Hide Chain';

  static String showSanad(bool isArabic) =>
      isArabic ? 'إظهار السند' : 'Show Chain';

  static String hideSanadSubtitle(bool isArabic) =>
      isArabic
          ? 'عرض المتن مباشرة دون سلسلة الإسناد الطويلة'
          : 'Focus on the hadith text without long narration chains';

  static String colorizeTextTitle(bool isArabic) =>
      isArabic ? 'تمييز السند وقول النبي ﷺ' : 'Colorize Chain & Prophetic Speech';

  static String colorizeTextSubtitle(bool isArabic) =>
      isArabic
          ? 'تلوين السند بلون هادئ وإبراز كلام النبي ﷺ بلون مميز'
          : 'Soft tone for chain of narration and accent tone for Prophetic speech';

  static String readingPreferencesSection(bool isArabic) =>
      isArabic ? 'تخصيص القراءة' : 'Reading Preferences';

  static String previewLabel(bool isArabic) =>
      isArabic ? 'معاينة مباشرة' : 'Live Preview';

  static String previewHadith(bool isArabic) => isArabic
      ? 'حَدَّثَنَا الْحُمَيْدِيُّ، قَالَ: حَدَّثَنَا سُفْيَانُ، عَنْ عُمَرَ بْنِ الْخَطَّابِ رَضِيَ اللَّهُ عَنْهُ قَالَ: سَمِعْتُ رَسُولَ اللَّهِ ﷺ يَقُولُ: «إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى».'
      : 'Narrated Umar ibn Al-Khattab: I heard the Messenger of Allah ﷺ say: "The reward of deeds depends upon the intentions and every person will get the reward according to what he has intended."';

  static String gradeAttribution(String scholar, String gradeLabel, bool isArabic) =>
      isArabic ? '$gradeLabel — $scholar' : '$gradeLabel — $scholar';

  // Grade labels
  static String gradeSahih(bool isArabic) => isArabic ? 'صحيح' : 'Sahih';
  static String gradeHasanSahih(bool isArabic) => isArabic ? 'حسن صحيح' : 'Hasan Sahih';
  static String gradeHasan(bool isArabic) => isArabic ? 'حسن' : 'Hasan';
  static String gradeSahihLighairihi(bool isArabic) => isArabic ? 'صحيح لغيره' : 'Sahih Lighairihi';
  static String gradeHasanLighairihi(bool isArabic) => isArabic ? 'حسن لغيره' : 'Hasan Lighairihi';
  static String gradeDaif(bool isArabic) => isArabic ? 'ضعيف' : 'Daif';
  static String gradeDaifJiddan(bool isArabic) => isArabic ? 'ضعيف جداً' : 'Very Weak';
  static String gradeMawdu(bool isArabic) => isArabic ? 'موضوع' : 'Fabricated';
  static String gradeMawquf(bool isArabic) => isArabic ? 'موقوف' : 'Mawquf';
  static String gradeAgreed(bool isArabic) => isArabic ? 'متفق عليه' : 'Agreed Upon';

  // Scholar attributions (Mainstream Sunni / Ash'ari / Maturidi / Azhari / Shami)
  static String scholarBukhari(bool isArabic) => isArabic ? 'أخرجه البخاري' : 'Sahih al-Bukhari';
  static String scholarMuslim(bool isArabic) => isArabic ? 'أخرجه مسلم' : 'Sahih Muslim';
  static String scholarAgreed(bool isArabic) => isArabic ? 'البخاري ومسلم' : 'Bukhari & Muslim';
  static String scholarAbuGhuddah(bool isArabic) =>
      isArabic ? 'الشيخ عبد الفتاح أبو غدة' : 'Shaykh Abd al-Fattah Abu Ghuddah';
  static String scholarArnaut(bool isArabic) =>
      isArabic ? 'الشيخ شعيب الأرنؤوط' : "Shaykh Shu'ayb al-Arnaut";
  static String scholarAbdulHamid(bool isArabic) =>
      isArabic ? 'الشيخ محيي الدين عبد الحميد' : 'Shaykh Muhyi al-Din Abd al-Hamid';
  static String scholarMaarouf(bool isArabic) =>
      isArabic ? 'د. بشار عواد معروف' : 'Dr. Bashar Awad Maarouf';
  static String scholarShakir(bool isArabic) =>
      isArabic ? 'الشيخ أحمد محمد شاكر' : 'Shaykh Ahmad Shakir';
  static String scholarBaqi(bool isArabic) =>
      isArabic ? 'محمد فؤاد عبد الباقي' : 'Muhammad Fuad Abd al-Baqi';
  static String scholarTirmidhi(bool isArabic) =>
      isArabic ? 'الإمام الترمذي' : 'Imam at-Tirmidhi';
  static String scholarNawawi(bool isArabic) =>
      isArabic ? 'الإمام يحيى بن شرف النووي' : 'Imam al-Nawawi';
  static String scholarIbnHajar(bool isArabic) =>
      isArabic ? 'الحافظ ابن حجر العسقلاني' : 'Al-Hafiz Ibn Hajar al-Asqalani';
  static String scholarEmbedded(bool isArabic) =>
      isArabic ? 'مُضمّن في الكتاب' : 'In-text ruling';

  static String babLabel(bool isArabic) =>
      isArabic ? 'الباب' : 'Sub-chapter';

  // Chapters & Reading view UI
  static String chaptersButtonLabel(bool isArabic) =>
      isArabic ? 'الأبواب' : 'Chapters';

  static String chaptersIndexTitle(bool isArabic) =>
      isArabic ? 'فهرس أبواب الكتاب' : 'Book Chapters';

  static String filterChaptersHint(bool isArabic) => isArabic
      ? 'ابحث في الأبواب برقم الباب أو اسمه...'
      : 'Search chapters by name or number...';

  static String noMatchingChapters(bool isArabic) =>
      isArabic ? 'لا توجد أبواب مطابقة لبحثك' : 'No matching chapters found';

  static String chapterHadithRange(int first, int last, bool isArabic) =>
      isArabic ? 'الأحاديث #$first - #$last' : 'Hadiths #$first - #$last';

  static String bookAndImamLink(bool isArabic) =>
      isArabic ? 'تعريف الكتاب وترجمة الإمام' : 'Book & Imam Info';

  static String jumpToHadithTitle(bool isArabic) =>
      isArabic ? 'انتقال إلى رقم الحديث' : 'Jump to Hadith #';

  static String jumpToHadithHint(int max, bool isArabic) =>
      isArabic ? 'أدخل رقم الحديث (1 - $max)' : 'Enter hadith number (1 - $max)';

  static String cancelLabel(bool isArabic) => isArabic ? 'إلغاء' : 'Cancel';

  static String goLabel(bool isArabic) => isArabic ? 'انتقال' : 'Go';

  // Split Sharh pane strings
  static String noSharhForHadith(bool isArabic) => isArabic
      ? 'لا يتوفر شرح مسجّل لهذا الحديث في هذا الكتاب'
      : 'No recorded commentary for this hadith';

  static String downloadSharhPrompt(String sizeMb, bool isArabic) => isArabic
      ? 'الشرح غير محمّل — حمّله مرة واحدة للقراءة بلا إنترنت ($sizeMb MB)'
      : 'Commentary not downloaded — download once for offline reading ($sizeMb MB)';

  static String downloadSharhBtn(bool isArabic) =>
      isArabic ? 'تحميل الشرح' : 'Download';

  static String downloadingSharh(int pct, bool isArabic) =>
      isArabic ? 'جاري التحميل... $pct%' : 'Downloading... $pct%';

  static String indexingSharh(bool isArabic) =>
      isArabic ? 'جاري فهرسة الشرح...' : 'Indexing commentary...';

  static String downloadFailedMsg(bool isArabic) => isArabic
      ? 'تعذّر التحميل، تأكد من الاتصال بالإنترنت'
      : 'Download failed. Check your connection.';

  static String manageSharhLabel(bool isArabic) =>
      isArabic ? 'إدارة الشروح' : 'Manage';

  static String copySharhTooltip(bool isArabic) =>
      isArabic ? 'نسخ الشرح' : 'Copy Commentary';

  static String shareSharhTooltip(bool isArabic) =>
      isArabic ? 'مشاركة الشرح' : 'Share Commentary';

  static String expandSharhTooltip(bool isArabic) =>
      isArabic ? 'توسيع الشرح' : 'Expand Commentary';

  static String collapseSharhTooltip(bool isArabic) =>
      isArabic ? 'تصغير الشرح' : 'Collapse Commentary';

  static String sanadTooltip(bool isHidden, bool isArabic) =>
      isHidden ? showSanad(isArabic) : hideSanad(isArabic);

  // Imam & Book overview strings
  static String bornHijri(int year, bool isArabic) =>
      isArabic ? 'وُلد $year هـ' : 'Born $year AH';

  static String diedHijri(int year, bool isArabic) =>
      isArabic ? 'توفي $year هـ' : 'Died $year AH';

  static String birthLabel(bool isArabic) => isArabic ? 'الميلاد' : 'Born';

  static String deathLabel(bool isArabic) => isArabic ? 'الوفاة' : 'Died';

  static String ageLabel(bool isArabic) => isArabic ? 'العمر' : 'Lifespan';

  static String hijriYearValue(int year, bool isArabic) =>
      isArabic ? '$year هـ' : '$year AH';

  static String ageYearsValue(int years, bool isArabic) =>
      isArabic ? '$years سنة هجرية' : '$years AH yrs';

  static String lifespanHijri(int birth, int death, bool isArabic) =>
      isArabic ? '$birth – $death هـ' : '$birth – $death AH';

  static String openBookAction(bool isArabic) =>
      isArabic ? 'قراءة الكتاب' : 'Read Book';

  static String continueBookAction(int hadithId, bool isArabic) =>
      isArabic ? 'متابعة القراءة (#$hadithId)' : 'Continue Reading (#$hadithId)';

  static String aboutBookSection(bool isArabic) =>
      isArabic ? 'نبذة عن الكتاب' : 'About the Book';

  static String gradingSummarySection(bool isArabic) =>
      isArabic ? 'منهج الحكم والتخريج' : 'Grading & Authenticity';

  static String imamBioSection(bool isArabic) =>
      isArabic ? 'سيرة الإمام' : 'Biography of the Imam';

  static String shareBookInfoTooltip(bool isArabic) =>
      isArabic ? 'مشاركة تعريف الكتاب' : 'Share Book Info';

  // Reading Options Bottom Sheet & Smooth Navigation
  static String readingOptionsTitle(bool isArabic) =>
      isArabic ? 'خيارات القراءة' : 'Reading Options';

  static String fontSizeLabel(bool isArabic) =>
      isArabic ? 'حجم الخط' : 'Font Size';

  static String fontStyleLabel(bool isArabic) =>
      isArabic ? 'نوع الخط' : 'Font Family';

  static String viewModeLabel(bool isArabic) =>
      isArabic ? 'طريقة العرض' : 'View Mode';

  static String previousHadithTooltip(bool isArabic) =>
      isArabic ? 'الحديث السابق' : 'Previous Hadith';

  static String nextHadithTooltip(bool isArabic) =>
      isArabic ? 'الحديث التالي' : 'Next Hadith';

  static String dragToResizeHint(bool isArabic) => isArabic
      ? 'اسحب لتغيير الحجم أو انقر مرتين للعودة للنصف'
      : 'Drag to resize or double-tap to reset';

  static String loadBookFailedTitle(bool isArabic) =>
      isArabic ? 'تعذّر تحميل الكتاب' : 'Could not load book';

  static String loadBookFailedSubtitle(bool isArabic) => isArabic
      ? 'حدث خطأ غير متوقع أثناء فتح الكتاب، يرجى المحاولة مجدداً'
      : 'An unexpected error occurred while opening the book. Please try again.';

  static String retryLabel(bool isArabic) =>
      isArabic ? 'إعادة المحاولة' : 'Try Again';

  static String authenticOnlyFilter(bool isArabic) =>
      isArabic ? 'صحيح وحسن فقط' : 'Authentic Only';

  static String jumpToSharh(bool isArabic) =>
      isArabic ? 'الشرح' : 'Sharh';

  static String backToHadith(bool isArabic) =>
      isArabic ? 'الحديث' : 'Hadith';

  static String backToTopOfHadith(bool isArabic) =>
      isArabic ? 'العودة إلى نص الحديث' : 'Back to Hadith';

  static String babsShort(int count, bool isArabic) =>
      isArabic ? '$count باب' : '$count sub-ch.';

  static String openChapterStart(bool isArabic) =>
      isArabic ? 'بداية الكتاب' : 'Start of Book';
}
