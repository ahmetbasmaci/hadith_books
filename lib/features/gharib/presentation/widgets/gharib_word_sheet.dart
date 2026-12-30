import 'package:flutter/material.dart';

import '../../../../core/core.dart';

/// Clean bottom sheet explaining a tapped classical Arabic word from Gharib al-Hadith.
class GharibWordSheet extends StatelessWidget {
  const GharibWordSheet({
    super.key,
    required this.entry,
  });

  final GharibWordEntry entry;

  static Future<void> show(BuildContext context, GharibWordEntry entry) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.themeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => GharibWordSheet(entry: entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSizes.largeSpace,
          AppSizes.mediumSpace,
          AppSizes.largeSpace,
          AppSizes.largeSpace,
        ),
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
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.secondary.withValues(alpha: isDark ? 0.22 : 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.menu_book_rounded, size: 14, color: colors.secondary),
                      const SizedBox(width: 6),
                      Text(
                        GharibStrings.sheetBadge(isArabic),
                        style: AppStyles.xSmall.bold.copyWith(color: colors.secondary),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              entry.displayWord,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: colors.primary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.natural.withValues(alpha: 0.2),
                  width: 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    GharibStrings.meaningLabelAr(isArabic),
                    style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.meaningAr,
                    textDirection: TextDirection.rtl,
                    style: AppStyles.normal.copyWith(
                      color: colors.onBackground,
                      height: 1.65,
                    ),
                  ),
                  if (entry.meaningEn.isNotEmpty) ...[
                    Divider(height: 20, color: colors.natural.withValues(alpha: 0.18)),
                    Text(
                      GharibStrings.meaningLabelEn(isArabic),
                      style: AppStyles.xSmall.bold.copyWith(color: colors.secondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.meaningEn,
                      textDirection: TextDirection.ltr,
                      style: AppStyles.small.copyWith(
                        color: colors.onBackground,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              GharibStrings.sourceLabel(isArabic),
              textAlign: TextAlign.center,
              style: AppStyles.xSmall.copyWith(color: colors.natural),
            ),
          ],
        ),
      ),
    );
  }
}
