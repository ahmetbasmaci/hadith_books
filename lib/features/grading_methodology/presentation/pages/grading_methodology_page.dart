import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../widgets/book_grading_reference_card.dart';
import '../widgets/grade_legend_card.dart';
import '../widgets/methodology_hero_card.dart';

class GradingMethodologyPage extends StatelessWidget {
  const GradingMethodologyPage({
    super.key,
    this.highlightBookId,
  });

  final int? highlightBookId;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final spotlightBook =
        highlightBookId != null ? GradingMethodologyConfig.forBook(highlightBookId!) : null;

    final sections = <(String, List<BookGradingReference>)>[
      (
        GradingMethodologyStrings.categorySahihayn(isArabic),
        GradingMethodologyConfig.bySourceType(GradingSourceType.sahihayn),
      ),
      (
        GradingMethodologyStrings.categoryVerifiedOffline(isArabic),
        GradingMethodologyConfig.bySourceType(GradingSourceType.verifiedOfflineScholars),
      ),
      (
        GradingMethodologyStrings.categoryEmbedded(isArabic),
        GradingMethodologyConfig.bySourceType(GradingSourceType.embeddedAuthorRulings),
      ),
      (
        GradingMethodologyStrings.categoryOriginalOnly(isArabic),
        GradingMethodologyConfig.bySourceType(GradingSourceType.originalTextOnly),
      ),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.xsmallSpace,
                vertical: AppSizes.smallSpace,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: colors.natural.withValues(alpha: 0.16),
                    width: 0.7,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const AppBackBtn(),
                  SizedBox(width: AppSizes.xsmallSpace),
                  Expanded(
                    child: Text(
                      GradingMethodologyStrings.pageTitle(isArabic),
                      style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.mediumSpace,
                  AppSizes.screenPadding,
                  AppSizes.xxLargeSpace + 24,
                ),
                children: [
                  if (spotlightBook != null) ...[
                    _SectionHeader(
                      title: GradingMethodologyStrings.currentBookSpotlightTitle(isArabic),
                      accent: colors.primary,
                    ),
                    const SizedBox(height: 10),
                    BookGradingReferenceCard(
                      reference: spotlightBook,
                      isHighlighted: true,
                    ),
                    const SizedBox(height: 20),
                  ],
                  const MethodologyHeroCard(),
                  const SizedBox(height: 16),
                  const GradeLegendCard(),
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: GradingMethodologyStrings.catalogSectionTitle(isArabic),
                    accent: colors.primary,
                  ),
                  for (final section in sections) ...[
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 3,
                            height: 14,
                            decoration: BoxDecoration(
                              color: colors.secondary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              section.$1,
                              style: AppStyles.small.bold.copyWith(color: colors.secondary),
                            ),
                          ),
                          Text(
                            HomeStrings.booksCountBadge(section.$2.length, isArabic),
                            style: AppStyles.xSmall.copyWith(color: colors.natural),
                          ),
                        ],
                      ),
                    ),
                    for (final book in section.$2) ...[
                      BookGradingReferenceCard(
                        reference: book,
                        isHighlighted: highlightBookId == book.bookId,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.accent,
  });

  final String title;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
          ),
        ),
      ],
    );
  }
}
