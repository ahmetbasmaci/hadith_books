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
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _triggerSearch(debounced: false);
    });
  }

  @override
  void didUpdateWidget(covariant HadithViewBodySearchedItems oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchText != widget.searchText ||
        oldWidget.chapterId != widget.chapterId ||
        oldWidget.allowedHadithKeys != widget.allowedHadithKeys ||
        oldWidget.selectedBookEnums != widget.selectedBookEnums) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _triggerSearch(debounced: true);
    }
  }

  void _triggerSearch({required bool debounced}) {
    final cubit = context.read<SearchCubit>();
    final langCode = context.localeCode;
    if (debounced) {
      cubit.searchDebounced(
        hadithBookEnums: widget.selectedBookEnums,
        query: widget.searchText,
        langCode: langCode,
        chapterId: widget.chapterId,
        allowedHadithKeys: widget.allowedHadithKeys,
      );
    } else {
      cubit.search(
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
    if (position.pixels >= position.maxScrollExtent - 320) {
      context.read<SearchCubit>().loadMore();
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
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: AppSizes.largeSpace),
            itemCount: loaded.items.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                final cubit = context.read<SearchCubit>();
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
                      onToggleBook: (bookId) {
                        if (_scrollController.hasClients) _scrollController.jumpTo(0);
                        cubit.toggleBookFilter(bookId);
                      },
                      onApplyBooks: (bookIds) {
                        if (_scrollController.hasClients) _scrollController.jumpTo(0);
                        cubit.applyBookFilter(bookIds);
                      },
                      onResetFilter: () {
                        if (_scrollController.hasClients) _scrollController.jumpTo(0);
                        cubit.applyBookFilter(const {});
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
              );
            },
          ),
        );
      },
    );
  }
}
