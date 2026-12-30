part of 'search_cubit.dart';

abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitialState extends SearchState {}

class SearchLoadingState extends SearchState {}

class SearchLoadedState extends SearchState {
  final String query;
  final List<SearchHadithInfoModel> items;
  final int totalCount;
  final int unfilteredTotalCount;
  final Map<int, int> bookResultCounts;
  final Set<int> selectedFilterBookIds;
  final List<String> highlightTerms;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isFiltering;
  final bool usedSynonymExpansion;
  final bool onlyAuthentic;

  const SearchLoadedState({
    required this.query,
    required this.items,
    required this.totalCount,
    this.unfilteredTotalCount = 0,
    this.bookResultCounts = const {},
    this.selectedFilterBookIds = const {},
    required this.highlightTerms,
    required this.hasMore,
    this.isLoadingMore = false,
    this.isFiltering = false,
    this.usedSynonymExpansion = false,
    this.onlyAuthentic = false,
  });

  bool get hasActiveBookFilter => selectedFilterBookIds.isNotEmpty;

  SearchLoadedState copyWith({
    String? query,
    List<SearchHadithInfoModel>? items,
    int? totalCount,
    int? unfilteredTotalCount,
    Map<int, int>? bookResultCounts,
    Set<int>? selectedFilterBookIds,
    List<String>? highlightTerms,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isFiltering,
    bool? usedSynonymExpansion,
    bool? onlyAuthentic,
  }) {
    return SearchLoadedState(
      query: query ?? this.query,
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      unfilteredTotalCount: unfilteredTotalCount ?? this.unfilteredTotalCount,
      bookResultCounts: bookResultCounts ?? this.bookResultCounts,
      selectedFilterBookIds: selectedFilterBookIds ?? this.selectedFilterBookIds,
      highlightTerms: highlightTerms ?? this.highlightTerms,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFiltering: isFiltering ?? this.isFiltering,
      usedSynonymExpansion: usedSynonymExpansion ?? this.usedSynonymExpansion,
      onlyAuthentic: onlyAuthentic ?? this.onlyAuthentic,
    );
  }

  @override
  List<Object?> get props => [
        query,
        items,
        totalCount,
        unfilteredTotalCount,
        bookResultCounts,
        selectedFilterBookIds,
        highlightTerms,
        hasMore,
        isLoadingMore,
        isFiltering,
        usedSynonymExpansion,
        onlyAuthentic,
      ];
}

class SearchErrorState extends SearchState {
  final String message;

  const SearchErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
