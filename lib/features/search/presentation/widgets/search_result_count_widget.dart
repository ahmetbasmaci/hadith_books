import 'package:flutter/material.dart';
import 'package:hadith_books/config/local/l10n.dart';
import 'package:hadith_books/core/core.dart';

class SearchResultCountWidget extends StatelessWidget {
  const SearchResultCountWidget({
    super.key,
    required this.resultCount,
    this.unfilteredTotalCount,
    this.hasMore = false,
    this.isExactCount = true,
  });

  final int resultCount;
  final int? unfilteredTotalCount;
  final bool hasMore;
  final bool isExactCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;

    if (resultCount == 0) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSizes.largeSpace),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
          border: Border.all(color: colors.natural.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 40,
              color: colors.natural,
            ),
            VerticalSpace.small(),
            Text(
              AppStrings.of(context).noResultsFounded,
              style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSizes.xsmallSpace),
            Text(
              SearchFilterStrings.noResultsHint(isArabic: isArabic),
              style: AppStyles.small.copyWith(color: colors.natural),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final label = SearchFilterStrings.resultsLabel(
      isArabic: isArabic,
      count: resultCount,
      unfilteredTotal: unfilteredTotalCount,
      approximate: !isExactCount && hasMore,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.mediumSpace,
        vertical: AppSizes.xsmallSpace + 2,
      ),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: context.isDark ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.manage_search_rounded, size: 18, color: colors.primary),
          HorizontalSpace.small(),
          Text(
            label,
            style: AppStyles.small.bold.copyWith(color: colors.primary),
          ),
        ],
      ),
    );
  }
}
