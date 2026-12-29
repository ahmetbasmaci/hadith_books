import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../src/app_router.dart';

/// Quick bottom sheet opened when tapping a [HadithGradeBadge].
/// Displays the ruling, scholar, and exact reference edition, with a 1-tap
/// CTA to the full Grading Methodology & References page highlighted on the book.
class HadithGradeDetailsSheet extends StatelessWidget {
  const HadithGradeDetailsSheet({
    super.key,
    required this.bookId,
    required this.grade,
  });

  final int bookId;
  final HadithGrade grade;

  static Future<void> show(
    BuildContext context, {
    required int bookId,
    required HadithGrade grade,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: context.themeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => HadithGradeDetailsSheet(bookId: bookId, grade: grade),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    final Color accent;
    final IconData icon;
    switch (grade.category) {
      case HadithGradeCategory.sahih:
        accent = colors.gradeSahih;
        icon = Icons.verified_rounded;
        break;
      case HadithGradeCategory.hasan:
        accent = colors.gradeHasan;
        icon = Icons.check_circle_outline_rounded;
        break;
      case HadithGradeCategory.daif:
      case HadithGradeCategory.mawdu:
        accent = colors.gradeDaif;
        icon = Icons.info_outline_rounded;
        break;
      case HadithGradeCategory.other:
        accent = colors.natural;
        icon = Icons.label_outline_rounded;
        break;
    }

    final referenceBook = GradingMethodologyConfig.referenceBookFor(
      bookId,
      grade.scholarCode,
      isArabic,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.natural.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.verified_user_rounded, color: colors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    GradingMethodologyStrings.sheetTitle(isArabic),
                    style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
                border: Border.all(
                  color: colors.natural.withValues(alpha: isDark ? 0.2 : 0.14),
                  width: 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        GradingMethodologyStrings.sheetGradeLabel(isArabic),
                        style: AppStyles.xSmall.bold.copyWith(color: colors.natural),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: accent.withValues(alpha: isDark ? 0.45 : 0.35),
                            width: 0.7,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 14, color: accent),
                            const SizedBox(width: 5),
                            Text(
                              grade.label(isArabic),
                              style: AppStyles.xSmall.bold.copyWith(color: accent),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Divider(
                    height: 20,
                    thickness: 0.7,
                    color: colors.natural.withValues(alpha: 0.16),
                  ),
                  Text(
                    GradingMethodologyStrings.sheetScholarLabel(isArabic),
                    style: AppStyles.xSmall.bold.copyWith(color: colors.natural),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    grade.scholar(isArabic),
                    style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                  ),
                  Divider(
                    height: 20,
                    thickness: 0.7,
                    color: colors.natural.withValues(alpha: 0.16),
                  ),
                  Text(
                    GradingMethodologyStrings.sheetReferenceLabel(isArabic),
                    style: AppStyles.xSmall.bold.copyWith(color: colors.natural),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    referenceBook,
                    style: AppStyles.small.copyWith(
                      color: colors.onBackground.withValues(alpha: 0.9),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  NavigatorHelper.pushNamed(
                    AppRoutes.gradingMethodologyPage,
                    extra: bookId,
                  );
                },
                icon: const Icon(Icons.menu_book_rounded, size: 20),
                label: Text(
                  GradingMethodologyStrings.sheetOpenMethodologyCta(isArabic),
                  style: AppStyles.small.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
