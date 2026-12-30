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
}
