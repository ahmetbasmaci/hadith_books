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
    this.chapterId,
    this.allowedHadithKeys,
  });

  final String searchText;
  final List<HadithBookEntity> hadithBookEntities;
  final int? chapterId;
  final Set<String>? allowedHadithKeys;

  @override
  State<HadithViewBodySearchedItems> createState() => _HadithViewBodySearchedItemsState();
}

class _HadithViewBodySearchedItemsState extends State<HadithViewBodySearchedItems> {
  final ScrollController _scrollController = ScrollController();
  late Map<String, HadithEntity> _hadithMap;
  late Map<int, HadithBookEntity> _bookMap;
  late List<HadithBooksEnum> _selectedBookEnums;

  @override
  void initState() {
    super.initState();
    _rebuildLookups();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _triggerSearch(debounced: false);
    });
  }

  @override
  void didUpdateWidget(covariant HadithViewBodySearchedItems oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hadithBookEntities != widget.hadithBookEntities) {
      _rebuildLookups();
    }
    if (oldWidget.searchText != widget.searchText ||
        oldWidget.chapterId != widget.chapterId ||
        oldWidget.allowedHadithKeys != widget.allowedHadithKeys ||
        oldWidget.hadithBookEntities != widget.hadithBookEntities) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _triggerSearch(debounced: true);
    }
  }

  void _rebuildLookups() {
    _bookMap = {for (final b in widget.hadithBookEntities) b.id: b};
    _hadithMap = {
      for (final book in widget.hadithBookEntities)
        for (final h in book.hadiths) '${h.bookId}_${h.chapterId}_${h.id}': h,
    };
    _selectedBookEnums = widget.hadithBookEntities
        .map((e) => HadithBooksEnum.values.firstWhere((en) => en.bookId == e.id))
        .toList();
  }

  void _triggerSearch({required bool debounced}) {
    final cubit = context.read<SearchCubit>();
    final langCode = context.localeCode;
    if (debounced) {
      cubit.searchDebounced(
        hadithBookEnums: _selectedBookEnums,
        query: widget.searchText,
        langCode: langCode,
        chapterId: widget.chapterId,
        allowedHadithKeys: widget.allowedHadithKeys,
      );
    } else {
      cubit.search(
        hadithBookEnums: _selectedBookEnums,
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
        final resolved = <(HadithEntity hadith, HadithBookEntity book)>[];
        for (final info in loaded.items) {
          final hadith = _hadithMap[info.cacheKey];
          final book = _bookMap[info.bookId];
          if (hadith != null && book != null) {
            resolved.add((hadith, book));
          }
        }

        return AppScrollbar(
          controller: _scrollController,
          child: ListView.builder(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            itemCount: resolved.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: EdgeInsets.all(AppSizes.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SearchResultCountWidget(resultCount: loaded.totalCount),
                      if (loaded.usedSynonymExpansion && loaded.totalCount > 0) ...[
                        SizedBox(height: AppSizes.xsmallSpace),
                        Text(
                          context.isArabicLang
                              ? 'تم توسيع البحث ليشمل كلمات ذات صلة بالمعنى'
                              : 'Expanded with related terms',
                          style: AppStyles.small.copyWith(color: context.themeColors.primary),
                        ),
                      ],
                    ],
                  ),
                );
              }

              if (index == resolved.length + 1) {
                if (loaded.isLoadingMore) {
                  return Padding(
                    padding: EdgeInsets.all(AppSizes.largeSpace),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                if (loaded.totalCount == 0) {
                  return const SizedBox.shrink();
                }
                if (!loaded.hasMore) {
                  return LoadedAllResultWidget(isHaveResult: resolved.isNotEmpty);
                }
                return const SizedBox(height: 24);
              }

              final pair = resolved[index - 1];
              return HadithCardItem(
                index: index,
                hadith: pair.$1,
                hadithBookEntity: pair.$2,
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
