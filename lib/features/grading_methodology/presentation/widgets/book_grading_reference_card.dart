import 'package:flutter/material.dart';

import '../../../../config/local/l10n.dart';
import '../../../../config/theme/theme_colors.dart';
import '../../../../core/core.dart';

class BookGradingReferenceCard extends StatelessWidget {
  const BookGradingReferenceCard({
    super.key,
    required this.reference,
    this.isHighlighted = false,
  });

  final BookGradingReference reference;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;
    final bookTitle = AppStrings.of(context).bookName(reference.bookEnum.name);

    final (Color pillColor, String pillText) = _sourceBadge(colors, isArabic);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
        border: Border.all(
          color: isHighlighted
              ? colors.primary
              : colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
          width: isHighlighted ? 1.5 : 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: isHighlighted
                ? colors.primary.withValues(alpha: isDark ? 0.2 : 0.1)
                : Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: isHighlighted ? 14 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  reference.bookEnum.bookImage,
                  width: 42,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            bookTitle,
                            style: AppStyles.normal.bold.copyWith(
                              color: colors.onBackground,
                              height: 1.3,
                            ),
                          ),
                        ),
                        if (isHighlighted) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              GradingMethodologyStrings.currentBookBadge(isArabic),
                              style: AppStyles.xSmall.bold.copyWith(
                                color: isDark ? const Color(0xFF14210B) : Colors.white,
                                fontSize: 10,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: pillColor.withValues(alpha: isDark ? 0.2 : 0.11),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: pillColor.withValues(alpha: isDark ? 0.42 : 0.3),
                          width: 0.6,
                        ),
                      ),
                      child: Text(
                        pillText,
                        style: AppStyles.xSmall.bold.copyWith(
                          color: pillColor,
                          fontSize: 10.5,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < reference.scholars.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _ScholarReferenceTile(scholar: reference.scholars[i]),
          ],
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 15, color: colors.natural),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  reference.coverageNote(isArabic),
                  style: AppStyles.xSmall.copyWith(
                    color: colors.natural,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  (Color, String) _sourceBadge(ThemeColors colors, bool isArabic) {
    switch (reference.sourceType) {
      case GradingSourceType.sahihayn:
        return (colors.gradeSahih, GradingMethodologyStrings.pillSahihayn(isArabic));
      case GradingSourceType.verifiedOfflineScholars:
        return (colors.primary, GradingMethodologyStrings.pillVerifiedOffline(isArabic));
      case GradingSourceType.embeddedAuthorRulings:
        return (colors.gradeHasan, GradingMethodologyStrings.pillEmbedded(isArabic));
      case GradingSourceType.originalTextOnly:
        return (colors.natural, GradingMethodologyStrings.pillOriginalOnly(isArabic));
    }
  }
}

class _ScholarReferenceTile extends StatelessWidget {
  const _ScholarReferenceTile({required this.scholar});

  final ScholarBookReference scholar;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
        border: Border.all(
          color: colors.natural.withValues(alpha: isDark ? 0.16 : 0.12),
          width: 0.7,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline_rounded, size: 15, color: colors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  scholar.scholarName(isArabic),
                  style: AppStyles.small.bold.copyWith(
                    color: colors.onBackground,
                    height: 1.35,
                  ),
                ),
              ),
              if (scholar.gradedCount != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: isDark ? 0.18 : 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    GradingMethodologyStrings.gradedCountBadge(scholar.gradedCount!, isArabic),
                    style: AppStyles.xSmall.bold.copyWith(
                      color: colors.primary,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.menu_book_outlined, size: 14, color: colors.secondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${GradingMethodologyStrings.referenceBookLabel(isArabic)} ${scholar.referenceBook(isArabic)}',
                  style: AppStyles.xSmall.copyWith(
                    color: colors.onBackground.withValues(alpha: 0.85),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
