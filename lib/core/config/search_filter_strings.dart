/// Centralized localized strings for search results count and per-book filtering UI.
/// Avoids hardcoded text literals inside search widgets.
class SearchFilterStrings {
  SearchFilterStrings._();

  static String filterBooks({required bool isArabic, int activeCount = 0}) {
    if (activeCount > 0) {
      return isArabic ? 'فلترة ($activeCount)' : 'Filter ($activeCount)';
    }
    return isArabic ? 'فلترة الكتب' : 'Filter Books';
  }

  static String filterSheetTitle({required bool isArabic}) =>
      isArabic ? 'فلترة النتائج حسب الكتاب' : 'Filter Results by Book';

  static String allBooks({required bool isArabic}) => isArabic ? 'الكل' : 'All';

  static String resetFilter({required bool isArabic}) => isArabic ? 'إظهار الكل' : 'Show All';

  static String applyFilter({required bool isArabic}) => isArabic ? 'تطبيق' : 'Apply';

  static String expandedByMeaning({required bool isArabic}) =>
      isArabic ? 'موسّع بالمعنى' : 'Expanded by meaning';

  static String resultsLabel({
    required bool isArabic,
    required int count,
    int? unfilteredTotal,
    bool approximate = false,
  }) {
    final countText = approximate ? '${count > 0 ? count - 1 : 0}+' : '$count';
    if (unfilteredTotal != null && unfilteredTotal > 0 && unfilteredTotal != count) {
      return isArabic ? 'النتائج: $countText من $unfilteredTotal حديث' : 'Showing $countText of $unfilteredTotal';
    }
    return isArabic ? 'النتائج: $countText حديث' : '$countText results';
  }

  static String booksMatchedSubtitle({
    required bool isArabic,
    required int matchedBooksCount,
    required int totalBooksCount,
    required int totalHadiths,
  }) {
    if (isArabic) {
      return '$totalHadiths حديث في $matchedBooksCount من أصل $totalBooksCount كتاباً';
    }
    return '$totalHadiths results across $matchedBooksCount of $totalBooksCount books';
  }

  static String noResultsHint({required bool isArabic}) => isArabic
      ? 'جرّب كلمة أقصر، أو رقم الحديث، أو اضغط مسافة للبحث الدقيق عن الكلمة'
      : 'Try a shorter keyword, a hadith number, or adjust the book filter';

  static String emptyBookSectionLabel({required bool isArabic}) =>
      isArabic ? 'كتب بلا نتائج لهذا البحث' : 'Books with no matches';
}
