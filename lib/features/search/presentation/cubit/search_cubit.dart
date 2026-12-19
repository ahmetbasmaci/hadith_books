import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/features/features.dart';

import '../../../../core/core.dart';

part 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final SearchUseCase _searchUseCase;
  final WarmUpSearchUseCase _warmUpSearchUseCase;

  SearchCubit(this._searchUseCase, this._warmUpSearchUseCase) : super(SearchInitialState());

  static const int pageSize = 20;
  static const Duration debounceDuration = Duration(milliseconds: 280);

  bool get isInSearchMode => searchText.isNotEmpty;
  final TextEditingController searchController = TextEditingController();
  String searchText = '';

  Timer? _debounceTimer;
  int _activeRequestId = 0;

  List<HadithBooksEnum> _activeBooks = const [];
  String _activeLangCode = 'ar';
  int? _activeChapterId;
  Set<String>? _activeAllowedHadithKeys;
  bool _includeSynonyms = true;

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

  /// Execute a fresh paginated search (resets offset to 0).
  Future<void> search({
    required List<HadithBooksEnum> hadithBookEnums,
    required String query,
    required String langCode,
    int? chapterId,
    Set<String>? allowedHadithKeys,
    bool includeSynonyms = true,
  }) async {
    final trimmed = query.trim();
    searchText = trimmed;
    _activeBooks = hadithBookEnums;
    _activeLangCode = langCode;
    _activeChapterId = chapterId;
    _activeAllowedHadithKeys = allowedHadithKeys;
    _includeSynonyms = includeSynonyms;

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
        sentence: trimmed,
        langCode: langCode,
        chapterId: chapterId,
        allowedHadithKeys: allowedHadithKeys,
        limit: pageSize,
        offset: 0,
        includeSynonyms: includeSynonyms,
      ),
    );

    if (isClosed || requestId != _activeRequestId) return;

    result.fold(
      (failure) => emit(SearchErrorState(failure.message)),
      (page) => emit(
        SearchLoadedState(
          query: trimmed,
          items: page.items,
          totalCount: page.totalCount,
          highlightTerms: page.highlightTerms,
          hasMore: page.hasMore,
          usedSynonymExpansion: page.usedSynonymExpansion,
        ),
      ),
    );
  }

  /// Load next page of results and append without losing scroll position.
  Future<void> loadMore() async {
    final current = state;
    if (current is! SearchLoadedState || current.isLoadingMore || !current.hasMore) return;

    final requestId = _activeRequestId;
    if (!isClosed) emit(current.copyWith(isLoadingMore: true));

    final result = await _searchUseCase(
      SearchParams(
        hadithBookEnums: _activeBooks,
        sentence: current.query,
        langCode: _activeLangCode,
        chapterId: _activeChapterId,
        allowedHadithKeys: _activeAllowedHadithKeys,
        limit: pageSize,
        offset: current.items.length,
        includeSynonyms: _includeSynonyms,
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
            totalCount: page.totalCount,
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
