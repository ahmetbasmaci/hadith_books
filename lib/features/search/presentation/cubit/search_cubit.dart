import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/features/features.dart';

import '../../../../core/core.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchUseCase _searchUseCase;
  final WarmUpSearchUseCase _warmUpSearchUseCase;
  final IDatabaseManager? _userDb;

  SearchCubit(this._searchUseCase, this._warmUpSearchUseCase, [this._userDb])
      : super(SearchInitialState());

  static const int pageSize = 20;
  static const int _maxRecentSearches = 8;
  static const Duration debounceDuration = Duration(milliseconds: 280);

  bool get isInSearchMode => searchText.isNotEmpty;
  final TextEditingController searchController = TextEditingController();
  String searchText = '';

  Timer? _debounceTimer;
  int _activeRequestId = 0;

  List<HadithBooksEnum> _activeBooks = const [];
  Set<int> _selectedFilterBookIds = const {};
  String _activeLangCode = 'ar';
  int? _activeChapterId;
  Set<String>? _activeAllowedHadithKeys;
  bool _includeSynonyms = true;
  bool _onlyAuthentic = false;
  double savedScrollOffset = 0.0;

  Future<List<String>> loadRecentSearches() async {
    final db = _userDb;
    if (db == null) return const [];
    try {
      final rows = await db.rawQuery(
        'SELECT ${RecentSearchTable.query} FROM ${RecentSearchTable.tableName} '
        'ORDER BY ${RecentSearchTable.searchedAt} DESC LIMIT $_maxRecentSearches',
      );
      return rows
          .map((r) => (r[RecentSearchTable.query] as String?) ?? '')
          .where((q) => q.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _recordRecentSearch(String query) async {
    final db = _userDb;
    final trimmed = query.trim();
    if (db == null || trimmed.length < 2) return;
    try {
      await db.insert(
        tableName: RecentSearchTable.tableName,
        values: {
          RecentSearchTable.query: trimmed,
          RecentSearchTable.searchedAt: DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (_) {}
  }

  Future<void> removeRecentSearch(String query) async {
    final db = _userDb;
    if (db == null) return;
    try {
      await db.deleteWhere(
        tableName: RecentSearchTable.tableName,
        where: '${RecentSearchTable.query} = ?',
        whereArgs: [query],
      );
    } catch (_) {}
  }

  Future<void> clearRecentSearches() async {
    final db = _userDb;
    if (db == null) return;
    try {
      await db.execute('DELETE FROM ${RecentSearchTable.tableName}');
    } catch (_) {}
  }

  void saveScrollOffset(double offset) {
    if (offset >= 0) {
      savedScrollOffset = offset;
    }
  }

  /// Returns true when the current [SearchLoadedState] already represents the exact
  /// requested query and scope, so remounting the results view should not reload or jump to top.
  bool hasLoadedSearchFor({
    required List<HadithBooksEnum> hadithBookEnums,
    required String query,
    required String langCode,
    int? chapterId,
    Set<String>? allowedHadithKeys,
    bool includeSynonyms = true,
  }) {
    final current = state;
    if (current is! SearchLoadedState) return false;
    return current.query == query &&
        _activeLangCode == langCode &&
        _activeChapterId == chapterId &&
        _includeSynonyms == includeSynonyms &&
        listEquals(_activeBooks, hadithBookEnums) &&
        _nullableSetsEqual(_activeAllowedHadithKeys, allowedHadithKeys);
  }

  bool _nullableSetsEqual(Set<String>? a, Set<String>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    return setEquals(a, b);
  }

  Future<void> warmUp() async {
    await _warmUpSearchUseCase(NoParams());
  }

  /// Debounced search trigger for typing in search bar.
  void searchDebounced({
    required List<HadithBooksEnum> hadithBookEnums,
    required String query,
    required String langCode,
    int? chapterId,
    Set<String>? allowedHadithKeys,
    bool includeSynonyms = true,
  }) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      search(
        hadithBookEnums: hadithBookEnums,
        query: query,
        langCode: langCode,
        chapterId: chapterId,
        allowedHadithKeys: allowedHadithKeys,
        includeSynonyms: includeSynonyms,
      );
    });
  }

  /// Execute a fresh paginated search (resets offset to 0 and computes exact per-book counts).
  Future<void> search({
    required List<HadithBooksEnum> hadithBookEnums,
    required String query,
    required String langCode,
    int? chapterId,
    Set<String>? allowedHadithKeys,
    bool includeSynonyms = true,
    bool force = false,
  }) async {
    final trimmed = query.trim();

    if (!force &&
        trimmed.isNotEmpty &&
        hasLoadedSearchFor(
          hadithBookEnums: hadithBookEnums,
          query: query,
          langCode: langCode,
          chapterId: chapterId,
          allowedHadithKeys: allowedHadithKeys,
          includeSynonyms: includeSynonyms,
        )) {
      return;
    }

    searchText = trimmed;
    _activeBooks = List<HadithBooksEnum>.unmodifiable(hadithBookEnums);
    _selectedFilterBookIds = const {};
    _activeLangCode = langCode;
    _activeChapterId = chapterId;
    _activeAllowedHadithKeys = allowedHadithKeys == null ? null : Set<String>.unmodifiable(allowedHadithKeys);
    _includeSynonyms = includeSynonyms;
    savedScrollOffset = 0.0;

    if (trimmed.isEmpty) {
      _activeRequestId++;
      if (!isClosed) emit(SearchInitialState());
      return;
    }

    final requestId = ++_activeRequestId;
    if (!isClosed) emit(SearchLoadingState());

    final result = await _searchUseCase(
      SearchParams(
        hadithBookEnums: hadithBookEnums,
        sentence: query,
        langCode: langCode,
        chapterId: chapterId,
        allowedHadithKeys: allowedHadithKeys,
        limit: pageSize,
        offset: 0,
        includeSynonyms: includeSynonyms,
        computeBookCounts: true,
        onlyAuthentic: _onlyAuthentic,
      ),
    );

    if (isClosed || requestId != _activeRequestId) return;

    result.fold(
      (failure) => emit(SearchErrorState(failure.message)),
      (page) {
        if (page.totalCount > 0) {
          unawaited(_recordRecentSearch(trimmed));
        }
        final unfilteredTotal = page.unfilteredTotalCount > 0
            ? page.unfilteredTotalCount
            : page.bookResultCounts.values.fold<int>(0, (sum, c) => sum + c);
        emit(
          SearchLoadedState(
            query: query,
            items: page.items,
            totalCount: page.totalCount,
            unfilteredTotalCount: unfilteredTotal > 0 ? unfilteredTotal : page.totalCount,
            bookResultCounts: page.bookResultCounts,
            selectedFilterBookIds: const {},
            highlightTerms: page.highlightTerms,
            hasMore: page.hasMore,
            usedSynonymExpansion: page.usedSynonymExpansion,
            onlyAuthentic: _onlyAuthentic,
          ),
        );
      },
    );
  }

  /// Filter current search results by one or more books while keeping exact per-book counts visible.
  /// Passing an empty set (or selecting every book in scope) resets the filter to show all books.
  Future<void> applyBookFilter(Set<int> bookIds) async {
    final current = state;
    if (current is! SearchLoadedState) return;

    final scopeIds = _activeBooks.map((e) => e.bookId).toSet();
    final normalized = bookIds.where(scopeIds.contains).toSet();
    final effectiveSelection = normalized.length >= scopeIds.length ? const <int>{} : normalized;

    if (_setsEqual(effectiveSelection, _selectedFilterBookIds)) return;

    _selectedFilterBookIds = effectiveSelection;
    savedScrollOffset = 0.0;
    final requestId = ++_activeRequestId;

    final result = await _searchUseCase(
      SearchParams(
        hadithBookEnums: _activeBooks,
        filterBookIds: effectiveSelection.isEmpty ? null : effectiveSelection,
        sentence: current.query,
        langCode: _activeLangCode,
        chapterId: _activeChapterId,
        allowedHadithKeys: _activeAllowedHadithKeys,
        limit: pageSize,
        offset: 0,
        includeSynonyms: _includeSynonyms,
        computeBookCounts: false,
        onlyAuthentic: _onlyAuthentic,
      ),
    );

    if (isClosed || requestId != _activeRequestId) return;

    result.fold(
      (failure) => emit(current.copyWith(isFiltering: false)),
      (page) {
        emit(
          current.copyWith(
            items: page.items,
            totalCount: page.totalCount,
            unfilteredTotalCount: page.unfilteredTotalCount > 0
                ? page.unfilteredTotalCount
                : current.unfilteredTotalCount,
            bookResultCounts: page.bookResultCounts,
            selectedFilterBookIds: effectiveSelection,
            highlightTerms: page.highlightTerms,
            hasMore: page.hasMore,
            isLoadingMore: false,
            isFiltering: false,
            usedSynonymExpansion: page.usedSynonymExpansion,
            onlyAuthentic: _onlyAuthentic,
          ),
        );
      },
    );
  }

  /// Instantly toggles Sahih & Hasan only filter directly against cached grade array (< 0.2 ms).
  Future<void> toggleAuthenticOnly() async {
    final current = state;
    if (current is! SearchLoadedState) return;
    _onlyAuthentic = !_onlyAuthentic;
    savedScrollOffset = 0.0;
    final requestId = ++_activeRequestId;

    final result = await _searchUseCase(
      SearchParams(
        hadithBookEnums: _activeBooks,
        filterBookIds: _selectedFilterBookIds.isEmpty ? null : _selectedFilterBookIds,
        sentence: current.query,
        langCode: _activeLangCode,
        chapterId: _activeChapterId,
        allowedHadithKeys: _activeAllowedHadithKeys,
        limit: pageSize,
        offset: 0,
        includeSynonyms: _includeSynonyms,
        computeBookCounts: false,
        onlyAuthentic: _onlyAuthentic,
      ),
    );

    if (isClosed || requestId != _activeRequestId) return;

    result.fold(
      (failure) => emit(current.copyWith(isFiltering: false)),
      (page) {
        emit(
          current.copyWith(
            items: page.items,
            totalCount: page.totalCount,
            unfilteredTotalCount: page.unfilteredTotalCount,
            bookResultCounts: page.bookResultCounts,
            highlightTerms: page.highlightTerms,
            hasMore: page.hasMore,
            isLoadingMore: false,
            isFiltering: false,
            usedSynonymExpansion: page.usedSynonymExpansion,
            onlyAuthentic: _onlyAuthentic,
          ),
        );
      },
    );
  }

  /// Toggle a single book chip in the quick filter bar.
  Future<void> toggleBookFilter(int bookId) async {
    final current = state;
    if (current is! SearchLoadedState) return;
    final updated = Set<int>.from(current.selectedFilterBookIds);
    if (updated.contains(bookId)) {
      updated.remove(bookId);
    } else {
      updated.add(bookId);
    }
    await applyBookFilter(updated);
  }

  bool _setsEqual(Set<int> a, Set<int> b) => a.length == b.length && a.containsAll(b);

  /// Load next page of results and append without losing scroll position.
  Future<void> loadMore() async {
    final current = state;
    if (current is! SearchLoadedState || current.isLoadingMore || current.isFiltering || !current.hasMore) return;

    final requestId = _activeRequestId;
    if (!isClosed) emit(current.copyWith(isLoadingMore: true));

    final result = await _searchUseCase(
      SearchParams(
        hadithBookEnums: _activeBooks,
        filterBookIds: _selectedFilterBookIds.isEmpty ? null : _selectedFilterBookIds,
        sentence: current.query,
        langCode: _activeLangCode,
        chapterId: _activeChapterId,
        allowedHadithKeys: _activeAllowedHadithKeys,
        limit: pageSize,
        offset: current.items.length,
        includeSynonyms: _includeSynonyms,
        computeBookCounts: false,
      ),
    );

    if (isClosed || requestId != _activeRequestId) return;

    result.fold(
      (failure) => emit(current.copyWith(isLoadingMore: false)),
      (page) {
        final merged = <SearchHadithInfoModel>[...current.items];
        final seen = current.items.toSet();
        for (final item in page.items) {
          if (seen.add(item)) {
            merged.add(item);
          }
        }
        emit(
          current.copyWith(
            items: merged,
            hasMore: page.hasMore,
            isLoadingMore: false,
            highlightTerms: page.highlightTerms,
            usedSynonymExpansion: page.usedSynonymExpansion,
          ),
        );
      },
    );
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    _activeRequestId++;
    searchText = '';
    savedScrollOffset = 0.0;
    searchController.clear();
    if (!isClosed) emit(SearchInitialState());
  }

  //! Search pages
  Future<void> showSearchPageByBookEnums(List<HadithBooksEnum> bookEnums) async {
    if (bookEnums.isEmpty) return;

    await _showSearchPage(
      hadithBookEntities: const [],
      selectedBookEnums: bookEnums,
    );
  }

  Future<void> showSearchPageBook(HadithBookEntity hadithBook) async {
    final bookEnum = HadithBooksEnum.values.firstWhere((e) => e.bookId == hadithBook.id);
    await _showSearchPage(
      hadithBookEntities: [hadithBook],
      selectedBookEnums: [bookEnum],
    );
  }

  Future<void> showSearchPageChapter(HadithBookEntity hadithBook, int chapterId) async {
    if (hadithBook.hadiths.isEmpty || hadithBook.chapters.isEmpty || chapterId == 0) return;

    final bookEnum = HadithBooksEnum.values.firstWhere((e) => e.bookId == hadithBook.id);
    final hadithBookCloned = hadithBook.clone();
    hadithBookCloned.hadiths.removeWhere((e) => e.chapterId != chapterId);

    await _showSearchPage(
      hadithBookEntities: [hadithBookCloned],
      selectedBookEnums: [bookEnum],
      chapterId: chapterId,
    );
  }

  Future<void> showSearchPageFavorite(List<HadithBookEntity> hadithBookEntities) async {
    if (hadithBookEntities.isEmpty) return;

    final allowedKeys = <String>{
      for (final book in hadithBookEntities)
        for (final h in book.hadiths) '${h.bookId}_${h.id}',
    };
    final bookEnums = hadithBookEntities
        .map((b) => HadithBooksEnum.values.firstWhere((e) => e.bookId == b.id))
        .toList();

    await _showSearchPage(
      hadithBookEntities: hadithBookEntities,
      selectedBookEnums: bookEnums,
      allowedHadithKeys: allowedKeys,
    );
  }

  Future<void> showSearchPageMultibleBooks(List<HadithBookEntity> hadithBookEntities) async {
    if (hadithBookEntities.isEmpty) return;

    final bookEnums = hadithBookEntities
        .map((b) => HadithBooksEnum.values.firstWhere((e) => e.bookId == b.id))
        .toList();

    await _showSearchPage(
      hadithBookEntities: hadithBookEntities,
      selectedBookEnums: bookEnums,
    );
  }

  Future<void> _showSearchPage({
    required List<HadithBookEntity> hadithBookEntities,
    required List<HadithBooksEnum> selectedBookEnums,
    int? chapterId,
    Set<String>? allowedHadithKeys,
  }) async {
    if (selectedBookEnums.isEmpty) return;

    unawaited(warmUp());

    await showSearch(
      context: AppConstants.context,
      delegate: AppSearchDelegate(
        child: (query, onPickQuery) => HadithViewSearchBodyPart(
          hadithBookEntities: hadithBookEntities,
          selectedBookEnums: selectedBookEnums,
          searchText: query,
          onPickQuery: onPickQuery,
          chapterId: chapterId,
          allowedHadithKeys: allowedHadithKeys,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    searchController.dispose();
    return super.close();
  }
}
