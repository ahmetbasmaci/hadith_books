import 'package:hadith_books/config/local/l10n.dart';
import '../../../features/features.dart';
import '../../core.dart';

class HadithLocalizationHelper {
  HadithLocalizationHelper._();

  static String getChapterTitle(ChapterEntity chapterEntity) {
    if (AppConstants.context.isArabicLang) {
      return chapterEntity.arabic;
    }
    return chapterEntity.english;
  }

  static String getHadithText(HadithEntity hadithEntity) {
    if (AppConstants.context.isArabicLang) {
      return hadithEntity.arabic;
    }
    return hadithEntity.english.text.isNotEmpty ? hadithEntity.english.text : hadithEntity.arabic;
  }

  static String getBabTitleForHadith(HadithEntity hadith, {String? chapterTitle}) {
    final isArabic = AppConstants.context.isArabicLang;
    final raw = isArabic
        ? (hadith.babArabic.isNotEmpty ? hadith.babArabic : hadith.babEnglish)
        : (hadith.babEnglish.isNotEmpty ? hadith.babEnglish : hadith.babArabic);
    final title = raw.trim();
    if (title.isEmpty) return '';
    if (chapterTitle != null && chapterTitle.trim().isNotEmpty) {
      final normBab = title.normalizeForSearch(isArabic: isArabic);
      final normChapter = chapterTitle.normalizeForSearch(isArabic: isArabic);
      if (normBab.isNotEmpty && normBab == normChapter) return '';
    }
    return title;
  }

  static String getHadithCopyText(HadithBookEntity hadithBookEntity, HadithEntity hadithEntity) {
    final isArabic = AppConstants.context.isArabicLang;
    final bookName = getBookName(hadithBookEntity);
    final chapterName = getHadithChapterNameByHadithEntity(hadithEntity, [hadithBookEntity]);
    final babName = getBabTitleForHadith(hadithEntity, chapterTitle: chapterName);
    final babLine = babName.isNotEmpty ? '\n- ${ReadingStrings.babLabel(isArabic)}: $babName' : '';

    return '''
- ${AppStrings.of(AppConstants.context).bookNameStr}: $bookName
- ${AppStrings.of(AppConstants.context).chapterName}: $chapterName$babLine
- ${AppStrings.of(AppConstants.context).hadithNumber}: ${hadithEntity.id}

${getHadithText(hadithEntity)}
'''.trim();
  }

  static String getBookName(HadithBookEntity hadithBookEntity) {
    final ctx = AppConstants.navigatorKey.currentContext;
    if (ctx != null) {
      final localized = hadithBookEntity.metadata.localizedName(ctx.isArabicLang);
      if (localized.isNotEmpty) return localized;
      return AppStrings.of(ctx).bookName(hadithBookEntity.metadata.name);
    }
    return hadithBookEntity.metadata.localizedName(true);
  }

  static String getBookAuther(Auther auther) {
    final ctx = AppConstants.navigatorKey.currentContext;
    if (ctx != null) {
      final localized = auther.localizedName(ctx.isArabicLang);
      if (localized.isNotEmpty) return localized;
      return AppStrings.of(ctx).autherName(auther.name);
    }
    return auther.localizedName(true);
  }

  static String getHadithChapterNameByHadithEntity(
      HadithEntity hadithEntity, List<HadithBookEntity> allHadithBookEntitys) {
    final book = allHadithBookEntitys.firstWhere(
      (element) => element.id == hadithEntity.bookId,
      orElse: () => HadithBookEntity.tempData(),
    );
    final chapter = book.chapters.firstWhere(
      (element) => element.id == hadithEntity.chapterId,
      orElse: () => ChapterEntity.empty(),
    );
    return AppConstants.context.isArabicLang ? chapter.arabic : chapter.english;
  }

  static String getChapterHadithsCount(HadithBookEntity hadithBookEntity, int chapterId) {
    final chapter = hadithBookEntity.chapters.firstWhere(
      (x) => x.id == chapterId,
      orElse: () => ChapterEntity.empty(),
    );
    if (chapter.hadithCount > 0) {
      return '${chapter.firstHadithId} - ${chapter.lastHadithId}  (${chapter.hadithCount})';
    }
    final hadiths = hadithBookEntity.hadiths.where((x) => x.chapterId == chapterId);
    if (hadiths.isEmpty) return '0';
    return '${hadiths.first.id} - ${hadiths.last.id}  (${hadiths.length})';
  }
}
