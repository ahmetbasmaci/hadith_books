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
  final List<String> highlightTerms;
  final bool hasMore;
  final bool isLoadingMore;
  final bool usedSynonymExpansion;

  const SearchLoadedState({
    required this.query,
    required this.items,
    required this.totalCount,
    required this.highlightTerms,
    required this.hasMore,
    this.isLoadingMore = false,
    this.usedSynonymExpansion = false,
  });

  SearchLoadedState copyWith({
    String? query,
    List<SearchHadithInfoModel>? items,
    int? totalCount,
    List<String>? highlightTerms,
    bool? hasMore,
    bool? isLoadingMore,
    bool? usedSynonymExpansion,
  }) {
    return SearchLoadedState(
      query: query ?? this.query,
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      highlightTerms: highlightTerms ?? this.highlightTerms,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      usedSynonymExpansion: usedSynonymExpansion ?? this.usedSynonymExpansion,
    );
  }

  @override
  List<Object?> get props => [
        query,
        items,
        totalCount,
        highlightTerms,
        hasMore,
        isLoadingMore,
        usedSynonymExpansion,
      ];
}

class SearchErrorState extends SearchState {
  final String message;

  const SearchErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
