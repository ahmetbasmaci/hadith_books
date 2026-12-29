import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class GradeLegendCard extends StatelessWidget {
  const GradeLegendCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Container(
      padding: EdgeInsets.all(AppSizes.largeSpace),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
        border: Border.all(
          color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.label_important_outline_rounded, color: colors.secondary, size: 20),
              const SizedBox(width: 8),
              Text(
                GradingMethodologyStrings.legendTitle(isArabic),
                style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _LegendItem(
            label: GradingMethodologyStrings.legendSahihTitle(isArabic),
            description: GradingMethodologyStrings.legendSahihDesc(isArabic),
            accent: colors.gradeSahih,
            icon: Icons.verified_rounded,
          ),
          const SizedBox(height: 10),
          _LegendItem(
            label: GradingMethodologyStrings.legendHasanTitle(isArabic),
            description: GradingMethodologyStrings.legendHasanDesc(isArabic),
            accent: colors.gradeHasan,
            icon: Icons.check_circle_outline_rounded,
          ),
          const SizedBox(height: 10),
          _LegendItem(
            label: GradingMethodologyStrings.legendDaifTitle(isArabic),
            description: GradingMethodologyStrings.legendDaifDesc(isArabic),
            accent: colors.gradeDaif,
            icon: Icons.info_outline_rounded,
          ),
          const SizedBox(height: 10),
          _LegendItem(
            label: GradingMethodologyStrings.legendOtherTitle(isArabic),
            description: GradingMethodologyStrings.legendOtherDesc(isArabic),
            accent: colors.natural,
            icon: Icons.label_outline_rounded,
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.description,
    required this.accent,
    required this.icon,
  });

  final String label;
  final String description;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: accent.withValues(alpha: isDark ? 0.45 : 0.35),
              width: 0.7,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: accent),
              const SizedBox(width: 4),
              Text(
                label,
                style: AppStyles.xSmall.bold.copyWith(
                  color: accent,
                  fontSize: 10.5,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            description,
            style: AppStyles.xSmall.copyWith(
              color: colors.natural,
              height: 1.55,
            ),
          ),
        ),
      ],
    );
  }
}
