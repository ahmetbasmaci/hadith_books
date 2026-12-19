class SearchHadithInfoModel {
  final int bookId;
  final int chapterId;
  final int hadithId;
  final double rank;

  const SearchHadithInfoModel({
    this.bookId = 0,
    this.chapterId = 0,
    this.hadithId = 0,
    this.rank = 0.0,
  });

  factory SearchHadithInfoModel.fromDbRow(Map<String, dynamic> row) {
    return SearchHadithInfoModel(
      bookId: (row['book_id'] as num?)?.toInt() ?? 0,
      chapterId: (row['chapter_id'] as num?)?.toInt() ?? 0,
      hadithId: (row['hadith_id'] as num?)?.toInt() ?? 0,
      rank: (row['rank'] as num?)?.toDouble() ?? 0.0,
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
  final List<String> highlightTerms;
  final bool hasMore;
  final bool usedSynonymExpansion;

  const SearchPageResult({
    required this.items,
    required this.totalCount,
    required this.highlightTerms,
    required this.hasMore,
    this.usedSynonymExpansion = false,
  });

  const SearchPageResult.empty()
      : items = const [],
        totalCount = 0,
        highlightTerms = const [],
        hasMore = false,
        usedSynonymExpansion = false;
}
