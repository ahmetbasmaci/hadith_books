import 'package:flutter/material.dart';
import 'package:hadith_books/core/core.dart';

/// Displays quick per-book count chips and a "Filter Books" button that opens
/// [SearchBookFilterSheet] showing exact match counts across every book in scope.
class SearchBookFilterBar extends StatelessWidget {
  const SearchBookFilterBar({
    super.key,
    required this.scopeBooks,
    required this.bookResultCounts,
    required this.selectedFilterBookIds,
    required this.unfilteredTotalCount,
    required this.onToggleBook,
    required this.onApplyBooks,
    required this.onResetFilter,
    this.onlyAuthentic = false,
    this.onToggleAuthenticOnly,
  });

  final List<HadithBooksEnum> scopeBooks;
  final Map<int, int> bookResultCounts;
  final Set<int> selectedFilterBookIds;
  final int unfilteredTotalCount;
  final ValueChanged<int> onToggleBook;
  final ValueChanged<Set<int>> onApplyBooks;
  final VoidCallback onResetFilter;
  final bool onlyAuthentic;
  final VoidCallback? onToggleAuthenticOnly;

  List<HadithBooksEnum> get _matchedBooksSorted {
    final matched = scopeBooks.where((b) => (bookResultCounts[b.bookId] ?? 0) > 0).toList();
    matched.sort((a, b) => (bookResultCounts[b.bookId] ?? 0).compareTo(bookResultCounts[a.bookId] ?? 0));
    return matched;
  }

  Future<void> _openFilterSheet(BuildContext context) async {
    final result = await showModalBottomSheet<Set<int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.themeColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.borderRadius)),
      ),
      builder: (_) => SearchBookFilterSheet(
        scopeBooks: scopeBooks,
        bookResultCounts: bookResultCounts,
        initialSelectedBookIds: selectedFilterBookIds,
        unfilteredTotalCount: unfilteredTotalCount,
      ),
    );
    if (result != null) {
      onApplyBooks(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchedBooks = _matchedBooksSorted;
    final hasAuthenticToggle = onToggleAuthenticOnly != null;
    if (!hasAuthenticToggle && (scopeBooks.length <= 1 || matchedBooks.isEmpty)) {
      return const SizedBox.shrink();
    }

    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    final hasFilter = selectedFilterBookIds.isNotEmpty;
    final leadingItems = hasAuthenticToggle ? 1 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
            itemCount: matchedBooks.length + 2 + leadingItems,
            separatorBuilder: (_, __) => SizedBox(width: AppSizes.smallSpace),
            itemBuilder: (context, index) {
              if (hasAuthenticToggle && index == 0) {
                return _FilterActionChip(
                  label: ReadingStrings.authenticOnlyFilter(isArabic),
                  icon: Icons.verified_outlined,
                  isActive: onlyAuthentic,
                  onTap: onToggleAuthenticOnly!,
                );
              }
              final idx = index - leadingItems;
              if (idx == 0) {
                return _FilterActionChip(
                  label: SearchFilterStrings.filterBooks(
                    isArabic: isArabic,
                    activeCount: selectedFilterBookIds.length,
                  ),
                  isActive: hasFilter,
                  onTap: () => _openFilterSheet(context),
                );
              }

              if (idx == 1) {
                return _BookCountChip(
                  label: SearchFilterStrings.allBooks(isArabic: isArabic),
                  count: unfilteredTotalCount,
                  isSelected: !hasFilter,
                  onTap: onResetFilter,
                );
              }

              final book = matchedBooks[idx - 2];
              final count = bookResultCounts[book.bookId] ?? 0;
              final isSelected = selectedFilterBookIds.contains(book.bookId);
              return _BookCountChip(
                label: book.bookName,
                count: count,
                isSelected: isSelected,
                onTap: () => onToggleBook(book.bookId),
              );
            },
          ),
        ),
        SizedBox(height: AppSizes.xsmallSpace),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
          child: Text(
            SearchFilterStrings.booksMatchedSubtitle(
              isArabic: isArabic,
              matchedBooksCount: matchedBooks.length,
              totalBooksCount: scopeBooks.length,
              totalHadiths: unfilteredTotalCount,
            ),
            style: AppStyles.xSmall.copyWith(color: colors.natural),
          ),
        ),
      ],
    );
  }
}

class _FilterActionChip extends StatelessWidget {
  const _FilterActionChip({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.icon = Icons.tune_rounded,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final bgColor = isActive ? colors.primary : colors.surface;
    final fgColor = isActive ? Colors.white : colors.primary;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.mediumSpace, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 6),
            border: Border.all(
              color: isActive ? colors.primary : colors.primary.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fgColor),
              SizedBox(width: AppSizes.xsmallSpace),
              Text(
                label,
                style: AppStyles.xSmall.bold.copyWith(color: fgColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookCountChip extends StatelessWidget {
  const _BookCountChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final bgColor = isSelected
        ? colors.primary.withValues(alpha: context.isDark ? 0.28 : 0.14)
        : colors.surface;
    final borderColor = isSelected ? colors.primary : colors.natural.withValues(alpha: 0.28);
    final textColor = isSelected ? colors.primary : colors.onBackground;
    final badgeBg = isSelected ? colors.primary : colors.natural.withValues(alpha: 0.16);
    final badgeFg = isSelected ? Colors.white : colors.onBackground;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.smallSpace + 2, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 6),
            border: Border.all(color: borderColor, width: isSelected ? 1.4 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppStyles.xSmall.bold.copyWith(color: textColor),
              ),
              SizedBox(width: AppSizes.xsmallSpace + 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: AppStyles.xSmall.bold.copyWith(color: badgeFg, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal bottom sheet showing exact search match counts for EVERY book in scope,
/// allowing instant multi-book filtering.
class SearchBookFilterSheet extends StatefulWidget {
  const SearchBookFilterSheet({
    super.key,
    required this.scopeBooks,
    required this.bookResultCounts,
    required this.initialSelectedBookIds,
    required this.unfilteredTotalCount,
  });

  final List<HadithBooksEnum> scopeBooks;
  final Map<int, int> bookResultCounts;
  final Set<int> initialSelectedBookIds;
  final int unfilteredTotalCount;

  @override
  State<SearchBookFilterSheet> createState() => _SearchBookFilterSheetState();
}

class _SearchBookFilterSheetState extends State<SearchBookFilterSheet> {
  late Set<int> _draftSelectedIds;

  @override
  void initState() {
    super.initState();
    _draftSelectedIds = Set<int>.from(widget.initialSelectedBookIds);
  }

  void _toggle(int bookId) {
    setState(() {
      if (_draftSelectedIds.contains(bookId)) {
        _draftSelectedIds.remove(bookId);
      } else {
        _draftSelectedIds.add(bookId);
      }
    });
  }

  void _resetAll() {
    setState(() {
      _draftSelectedIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;

    final matchedBooks = widget.scopeBooks
        .where((b) => (widget.bookResultCounts[b.bookId] ?? 0) > 0)
        .toList()
      ..sort((a, b) => (widget.bookResultCounts[b.bookId] ?? 0).compareTo(widget.bookResultCounts[a.bookId] ?? 0));
    final zeroBooks = widget.scopeBooks.where((b) => (widget.bookResultCounts[b.bookId] ?? 0) == 0).toList();

    final selectedTotal = _draftSelectedIds.isEmpty
        ? widget.unfilteredTotalCount
        : _draftSelectedIds.fold<int>(0, (sum, id) => sum + (widget.bookResultCounts[id] ?? 0));

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.78),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            AppSizes.smallSpace,
            AppSizes.screenPadding,
            AppSizes.mediumSpace,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: EdgeInsets.only(bottom: AppSizes.smallSpace),
                  decoration: BoxDecoration(
                    color: colors.natural.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Text(
                SearchFilterStrings.filterSheetTitle(isArabic: isArabic),
                style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSizes.xsmallSpace),
              Text(
                SearchFilterStrings.booksMatchedSubtitle(
                  isArabic: isArabic,
                  matchedBooksCount: matchedBooks.length,
                  totalBooksCount: widget.scopeBooks.length,
                  totalHadiths: widget.unfilteredTotalCount,
                ),
                style: AppStyles.xSmall.copyWith(color: colors.natural),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSizes.smallSpace),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _draftSelectedIds.isEmpty ? null : _resetAll,
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: Text(SearchFilterStrings.resetFilter(isArabic: isArabic)),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(_draftSelectedIds),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSizes.largeSpace,
                        vertical: AppSizes.smallSpace,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                      ),
                    ),
                    child: Text(
                      '${SearchFilterStrings.applyFilter(isArabic: isArabic)} ($selectedTotal)',
                      style: AppStyles.small.bold.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
              const Divider(),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    for (final book in matchedBooks)
                      _BookFilterSheetTile(
                        bookName: book.bookName,
                        count: widget.bookResultCounts[book.bookId] ?? 0,
                        isSelected: _draftSelectedIds.contains(book.bookId),
                        enabled: true,
                        onTap: () => _toggle(book.bookId),
                      ),
                    if (zeroBooks.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.fromLTRB(4, AppSizes.mediumSpace, 4, AppSizes.xsmallSpace),
                        child: Text(
                          SearchFilterStrings.emptyBookSectionLabel(isArabic: isArabic),
                          style: AppStyles.xSmall.bold.copyWith(color: colors.natural),
                        ),
                      ),
                      for (final book in zeroBooks)
                        _BookFilterSheetTile(
                          bookName: book.bookName,
                          count: 0,
                          isSelected: false,
                          enabled: false,
                          onTap: null,
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookFilterSheetTile extends StatelessWidget {
  const _BookFilterSheetTile({
    required this.bookName,
    required this.count,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
  });

  final String bookName;
  final int count;
  final bool isSelected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final bgColor = isSelected
        ? colors.primary.withValues(alpha: context.isDark ? 0.22 : 0.1)
        : colors.surface.withValues(alpha: enabled ? 1.0 : 0.5);

    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.xsmallSpace + 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
        border: Border.all(
          color: isSelected ? colors.primary : colors.natural.withValues(alpha: enabled ? 0.22 : 0.12),
          width: isSelected ? 1.4 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.mediumSpace, vertical: AppSizes.smallSpace + 2),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.check_box_rounded
                      : (enabled ? Icons.check_box_outline_blank_rounded : Icons.remove_circle_outline_rounded),
                  size: 22,
                  color: isSelected
                      ? colors.primary
                      : colors.natural.withValues(alpha: enabled ? 0.8 : 0.4),
                ),
                SizedBox(width: AppSizes.smallSpace + 2),
                Expanded(
                  child: Text(
                    bookName,
                    style: AppStyles.small.bold.copyWith(
                      color: enabled ? colors.onBackground : colors.natural.withValues(alpha: 0.6),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: AppSizes.smallSpace),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: enabled
                        ? (isSelected ? colors.primary : colors.primary.withValues(alpha: context.isDark ? 0.22 : 0.12))
                        : colors.natural.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: AppStyles.xSmall.bold.copyWith(
                      color: enabled
                          ? (isSelected ? Colors.white : colors.primary)
                          : colors.natural.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
