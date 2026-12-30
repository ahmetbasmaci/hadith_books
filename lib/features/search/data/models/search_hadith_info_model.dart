import '../../../features.dart';

class SearchHadithInfoModel {
  final int bookId;
  final int chapterId;
  final int hadithId;
  final double rank;
  final HadithEntity? hadith;
  final String bookName;
  final String chapterArabic;
  final String chapterEnglish;

  const SearchHadithInfoModel({
    this.bookId = 0,
    this.chapterId = 0,
    this.hadithId = 0,
    this.rank = 0.0,
    this.hadith,
    this.bookName = '',
    this.chapterArabic = '',
    this.chapterEnglish = '',
  });

  factory SearchHadithInfoModel.fromDbRow(Map<String, dynamic> row) {
    final bookId = (row['book_id'] as num?)?.toInt() ?? 0;
    final chapterId = (row['chapter_id'] as num?)?.toInt() ?? 0;
    final hadithId = (row['hadith_id'] as num?)?.toInt() ?? 0;

    HadithEntity? hadith;
    if (row.containsKey('arabic')) {
      hadith = HadithEntity(
        id: hadithId,
        chapterId: chapterId,
        bookId: bookId,
        arabic: (row['arabic'] as String?) ?? '',
        english: HadithEnglishInfo(
          narrator: (row['english_narrator'] as String?) ?? '',
          text: (row['english_text'] as String?) ?? '',
        ),
        babArabic: (row['bab_arabic'] as String?) ?? '',
        babEnglish: (row['bab_english'] as String?) ?? '',
        gradeCode: row['grade_code'] as String?,
        scholarCode: row['scholar_code'] as String?,
        gradeCategory: (row['grade_category'] as num?)?.toInt() ?? 0,
      );
    }

    return SearchHadithInfoModel(
      bookId: bookId,
      chapterId: chapterId,
      hadithId: hadithId,
      rank: (row['rank'] as num?)?.toDouble() ?? 0.0,
      hadith: hadith,
      bookName: (row['book_name'] as String?) ?? '',
      chapterArabic: (row['chapter_arabic'] as String?) ?? '',
      chapterEnglish: (row['chapter_english'] as String?) ?? '',
    );
  }

  String get cacheKey => '${bookId}_${chapterId}_$hadithId';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchHadithInfoModel &&
          runtimeType == other.runtimeType &&
          bookId == other.bookId &&
          chapterId == other.chapterId &&
          hadithId == other.hadithId;

  @override
  int get hashCode => Object.hash(bookId, chapterId, hadithId);
}

class SearchPageResult {
  final List<SearchHadithInfoModel> items;
  final int totalCount;
  final int unfilteredTotalCount;
  final Map<int, int> bookResultCounts;
  final List<String> highlightTerms;
  final bool hasMore;
  final bool usedSynonymExpansion;

  const SearchPageResult({
    required this.items,
    required this.totalCount,
    this.unfilteredTotalCount = 0,
    this.bookResultCounts = const {},
    required this.highlightTerms,
    required this.hasMore,
    this.usedSynonymExpansion = false,
  });

  const SearchPageResult.empty()
      : items = const [],
        totalCount = 0,
        unfilteredTotalCount = 0,
        bookResultCounts = const {},
        highlightTerms = const [],
        hasMore = false,
        usedSynonymExpansion = false;
}
