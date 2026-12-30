import '../enums/hadith_books_enum.dart';

/// Metadata for a downloadable classical hadith commentary (Sharh) package.
class SharhBookConfig {
  final HadithBooksEnum bookEnum;
  final String fileName;
  final String sharhTitleAr;
  final String sharhTitleEn;
  final String authorAr;
  final String authorEn;
  final int approxBytes;
  final String? sha256;

  const SharhBookConfig({
    required this.bookEnum,
    required this.fileName,
    required this.sharhTitleAr,
    required this.sharhTitleEn,
    required this.authorAr,
    required this.authorEn,
    required this.approxBytes,
    this.sha256,
  });

  int get bookId => bookEnum.bookId;

  String get downloadUrl => '${SharhConfig.baseUrl}/$fileName';

  double get approxSizeMb => approxBytes / (1024 * 1024);
}

/// Centralized configuration for downloadable Sharh packages (no hardcoded URLs in UI/data layers).
class SharhConfig {
  SharhConfig._();

  static const String baseUrl = String.fromEnvironment(
    'SHARH_BASE_URL',
    defaultValue: 'https://raw.githubusercontent.com/ahmetbasmaci/hadith_sharh_data/main',
  );

  static const String databaseFileName = 'hadith_sharh.db';
  static const int databaseVersion = 1;
  static const int maxDownloadBytes = 25 * 1024 * 1024;
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 120);

  static const List<SharhBookConfig> catalog = [
    SharhBookConfig(
      bookEnum: HadithBooksEnum.bukhari,
      fileName: 'sharh_bukhari.json.gz',
      sharhTitleAr: 'فتح الباري بشرح صحيح البخاري',
      sharhTitleEn: 'Fath al-Bari (Sahih al-Bukhari)',
      authorAr: 'الحافظ ابن حجر العسقلاني',
      authorEn: 'Ibn Hajar al-Asqalani',
      approxBytes: 11615176,
    ),
    SharhBookConfig(
      bookEnum: HadithBooksEnum.muslim,
      fileName: 'sharh_muslim.json.gz',
      sharhTitleAr: 'المنهاج شرح صحيح مسلم',
      sharhTitleEn: 'Sharh Sahih Muslim',
      authorAr: 'الإمام يحيى بن شرف النووي',
      authorEn: 'Imam al-Nawawi',
      approxBytes: 1597594,
    ),
    SharhBookConfig(
      bookEnum: HadithBooksEnum.abudawud,
      fileName: 'sharh_abudawud.json.gz',
      sharhTitleAr: 'عون المعبود شرح سنن أبي داود',
      sharhTitleEn: 'Awn al-Mabud (Sunan Abi Dawud)',
      authorAr: 'شمس الحق العظيم آبادي',
      authorEn: 'Shams al-Haqq al-Azimabadi',
      approxBytes: 3057486,
    ),
    SharhBookConfig(
      bookEnum: HadithBooksEnum.tirmidhi,
      fileName: 'sharh_tirmidhi.json.gz',
      sharhTitleAr: 'تحفة الأحوذي بشرح جامع الترمذي',
      sharhTitleEn: 'Tuhfat al-Ahwadhi (Jami at-Tirmidhi)',
      authorAr: 'محمد عبد الرحمن المباركفوري',
      authorEn: 'Al-Mubarakfuri',
      approxBytes: 2593524,
    ),
    SharhBookConfig(
      bookEnum: HadithBooksEnum.nasai,
      fileName: 'sharh_nasai.json.gz',
      sharhTitleAr: 'حاشية السندي على سنن النسائي',
      sharhTitleEn: 'Hashiyat as-Sindi (Sunan an-Nasai)',
      authorAr: 'نور الدين الحسيني السندي',
      authorEn: 'Nur al-Din as-Sindi',
      approxBytes: 303526,
    ),
    SharhBookConfig(
      bookEnum: HadithBooksEnum.ibnmajah,
      fileName: 'sharh_ibnmajah.json.gz',
      sharhTitleAr: 'حاشية السندي على سنن ابن ماجه',
      sharhTitleEn: 'Hashiyat as-Sindi (Sunan Ibn Majah)',
      authorAr: 'نور الدين الحسيني السندي',
      authorEn: 'Nur al-Din as-Sindi',
      approxBytes: 335542,
    ),
    SharhBookConfig(
      bookEnum: HadithBooksEnum.malik,
      fileName: 'sharh_malik.json.gz',
      sharhTitleAr: 'شرح الزرقاني على موطأ مالك',
      sharhTitleEn: 'Sharh az-Zarqani (Muwatta Malik)',
      authorAr: 'محمد بن عبد الباقي الزرقاني',
      authorEn: 'Muhammad az-Zarqani',
      approxBytes: 1962402,
    ),
    SharhBookConfig(
      bookEnum: HadithBooksEnum.bulughAlmaram,
      fileName: 'sharh_bulugh_almaram.json.gz',
      sharhTitleAr: 'إعلام الأنام شرح بلوغ المرام',
      sharhTitleEn: "I'lam al-Anam (Bulugh al-Maram)",
      authorAr: 'أ.د. نور الدين عتر',
      authorEn: 'Prof. Dr. Nur al-Din Itr',
      approxBytes: 1236092,
    ),
  ];

  static SharhBookConfig? byBookId(int bookId) {
    for (final item in catalog) {
      if (item.bookId == bookId) return item;
    }
    return null;
  }

  static bool hasSharhForBook(int bookId) => byBookId(bookId) != null;
}
