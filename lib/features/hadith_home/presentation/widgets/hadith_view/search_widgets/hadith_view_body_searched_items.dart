import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../config/local/l10n.dart';
import '../../../../../../core/core.dart';
import '../../../../../features.dart';

class HadithViewBodySearchedItems extends StatefulWidget {
  const HadithViewBodySearchedItems({
    super.key,
    required this.searchText,
    required this.hadithBookEntities,
    required this.selectedBookEnums,
    this.chapterId,
    this.allowedHadithKeys,
  });

  final String searchText;
  final List<HadithBookEntity> hadithBookEntities;
  final List<HadithBooksEnum> selectedBookEnums;
  final int? chapterId;
  final Set<String>? allowedHadithKeys;

  @override
  State<HadithViewBodySearchedItems> createState() => _HadithViewBodySearchedItemsState();
}

class _HadithViewBodySearchedItemsState extends State<HadithViewBodySearchedItems> {
  late final ScrollController _scrollController;
  late SearchCubit _searchCubit;
  bool _pendingScrollRestore = false;

  @override
  void initState() {
    super.initState();
    _searchCubit = context.read<SearchCubit>();
    final savedOffset = _searchCubit.savedScrollOffset;
    _scrollController = ScrollController(initialScrollOffset: savedOffset);
    _scrollController.addListener(_onScroll);
    _pendingScrollRestore = savedOffset > 0;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final langCode = context.localeCode;
      if (!_searchCubit.hasLoadedSearchFor(
        hadithBookEnums: widget.selectedBookEnums,
        query: widget.searchText,
        langCode: langCode,
        chapterId: widget.chapterId,
        allowedHadithKeys: widget.allowedHadithKeys,
      )) {
        _pendingScrollRestore = false;
        _triggerSearch(debounced: false);
      } else {
        _restoreScrollOffsetIfNeeded();
      }
    });
  }

  void _restoreScrollOffsetIfNeeded() {
    if (!_pendingScrollRestore || !_scrollController.hasClients) return;
    final target = _searchCubit.savedScrollOffset;
    final maxExtent = _scrollController.position.maxScrollExtent;
    final clamped = target.clamp(0.0, maxExtent);
    if ((_scrollController.offset - clamped).abs() > 0.5) {
      _scrollController.jumpTo(clamped);
    }
    _pendingScrollRestore = false;
  }

  @override
  void didUpdateWidget(covariant HadithViewBodySearchedItems oldWidget) {
    super.didUpdateWidget(oldWidget);
    final booksChanged = !listEquals(oldWidget.selectedBookEnums, widget.selectedBookEnums);
    final allowedChanged = !((oldWidget.allowedHadithKeys == null && widget.allowedHadithKeys == null) ||
        (oldWidget.allowedHadithKeys != null &&
            widget.allowedHadithKeys != null &&
            setEquals(oldWidget.allowedHadithKeys, widget.allowedHadithKeys)));

    if (oldWidget.searchText != widget.searchText ||
        oldWidget.chapterId != widget.chapterId ||
        allowedChanged ||
        booksChanged) {
      _pendingScrollRestore = false;
      _searchCubit.saveScrollOffset(0.0);
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _triggerSearch(debounced: true);
    }
  }

  void _triggerSearch({required bool debounced}) {
    final langCode = context.localeCode;
    if (debounced) {
      _searchCubit.searchDebounced(
        hadithBookEnums: widget.selectedBookEnums,
        query: widget.searchText,
        langCode: langCode,
        chapterId: widget.chapterId,
        allowedHadithKeys: widget.allowedHadithKeys,
      );
    } else {
      _searchCubit.search(
        hadithBookEnums: widget.selectedBookEnums,
        query: widget.searchText,
        langCode: langCode,
        chapterId: widget.chapterId,
        allowedHadithKeys: widget.allowedHadithKeys,
      );
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (!_pendingScrollRestore && _searchCubit.state is SearchLoadedState) {
      _searchCubit.saveScrollOffset(position.pixels);
    }
    if (position.pixels >= position.maxScrollExtent - 320) {
      _searchCubit.loadMore();
    }
  }

  void _handleBeforeOpenResult() {
    if (_scrollController.hasClients) {
      _searchCubit.saveScrollOffset(_scrollController.offset);
    }
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _resetScrollToTop() {
    _pendingScrollRestore = false;
    _searchCubit.saveScrollOffset(0.0);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  HadithBookEntity _buildLightweightBookEntity(SearchHadithInfoModel info) {
    return HadithBookEntity(
      id: info.bookId,
      metadata: MetadataEntity(
        autherId: 0,
        length: 0,
        name: info.bookName,
        description: '',
      ),
      chapters: [
        ChapterEntity(
          id: info.chapterId,
          bookId: info.bookId,
          arabic: info.chapterArabic,
          english: info.chapterEnglish,
        ),
      ],
      hadiths: const [],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        if (state is SearchLoadingState || state is SearchInitialState) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is SearchErrorState) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(AppSizes.screenPadding),
              child: Text(
                AppStrings.of(context).somethingWentWrong,
                style: AppStyles.normal.copyWith(color: context.themeColors.error),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final loaded = state as SearchLoadedState;
        final isArabic = context.isArabicLang;

        return AppScrollbar(
          controller: _scrollController,
          child: ListView.builder(
            key: PageStorageKey<String>('search_results_${loaded.query}'),
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: AppSizes.largeSpace),
            itemCount: loaded.items.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSizes.screenPadding,
                        AppSizes.mediumSpace,
                        AppSizes.screenPadding,
                        AppSizes.smallSpace,
                      ),
                      child: Wrap(
                        spacing: AppSizes.smallSpace,
                        runSpacing: AppSizes.smallSpace,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SearchResultCountWidget(
                            resultCount: loaded.totalCount,
                            unfilteredTotalCount: loaded.hasActiveBookFilter ? loaded.unfilteredTotalCount : null,
                            hasMore: loaded.hasMore,
                            isExactCount: loaded.bookResultCounts.isNotEmpty || !loaded.hasMore,
                          ),
                          if (loaded.usedSynonymExpansion && loaded.items.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSizes.mediumSpace,
                                vertical: AppSizes.xsmallSpace + 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.themeColors.secondary.withValues(alpha: context.isDark ? 0.18 : 0.1),
                                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.auto_awesome_rounded, size: 15, color: context.themeColors.secondary),
                                  SizedBox(width: AppSizes.xsmallSpace),
                                  Text(
                                    SearchFilterStrings.expandedByMeaning(isArabic: isArabic),
                                    style: AppStyles.xSmall.bold.copyWith(color: context.themeColors.secondary),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    SearchBookFilterBar(
                      scopeBooks: widget.selectedBookEnums,
                      bookResultCounts: loaded.bookResultCounts,
                      selectedFilterBookIds: loaded.selectedFilterBookIds,
                      unfilteredTotalCount: loaded.unfilteredTotalCount,
                      onlyAuthentic: loaded.onlyAuthentic,
                      onToggleAuthenticOnly: () {
                        _resetScrollToTop();
                        _searchCubit.toggleAuthenticOnly();
                      },
                      onToggleBook: (bookId) {
                        _resetScrollToTop();
                        _searchCubit.toggleBookFilter(bookId);
                      },
                      onApplyBooks: (bookIds) {
                        _resetScrollToTop();
                        _searchCubit.applyBookFilter(bookIds);
                      },
                      onResetFilter: () {
                        _resetScrollToTop();
                        _searchCubit.applyBookFilter(const {});
                      },
                    ),
                    if (loaded.isFiltering)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSizes.screenPadding,
                          vertical: AppSizes.xsmallSpace,
                        ),
                        child: const LinearProgressIndicator(minHeight: 2),
                      )
                    else
                      SizedBox(height: AppSizes.smallSpace),
                  ],
                );
              }

              if (index == loaded.items.length + 1) {
                if (loaded.isLoadingMore) {
                  return Padding(
                    padding: EdgeInsets.all(AppSizes.largeSpace),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                if (loaded.items.isEmpty) {
                  return const SizedBox.shrink();
                }
                if (!loaded.hasMore) {
                  return LoadedAllResultWidget(isHaveResult: loaded.items.isNotEmpty);
                }
                return const SizedBox(height: 28);
              }

              final info = loaded.items[index - 1];
              final hadith = info.hadith;
              if (hadith == null) return const SizedBox.shrink();

              return HadithCardItem(
                key: ValueKey('search_${info.cacheKey}'),
                index: index,
                hadith: hadith,
                hadithBookEntity: _buildLightweightBookEntity(info),
                showBookTitle: true,
                searchText: loaded.query,
                highlightTerms: loaded.highlightTerms,
                isPageView: false,
                onBeforeOpen: _handleBeforeOpenResult,
              );
            },
          ),
        );
      },
    );
  }
}
