import 'package:flutter/material.dart';

import '../../../../core/core.dart';

class MethodologyHeroCard extends StatelessWidget {
  const MethodologyHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Container(
      padding: EdgeInsets.all(AppSizes.largeSpace),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: isDark
              ? [const Color(0xFF17271E), colors.surface]
              : [const Color(0xFFF2F7EE), colors.surface],
        ),
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
        border: Border.all(
          color: colors.primary.withValues(alpha: isDark ? 0.35 : 0.24),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.verified_user_rounded,
                  color: colors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      GradingMethodologyStrings.heroTitle(isArabic),
                      style: AppStyles.titleSmall.bold.copyWith(
                        color: colors.onBackground,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      GradingMethodologyStrings.heroSubtitle(isArabic),
                      style: AppStyles.xSmall.bold.copyWith(
                        color: colors.primary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            GradingMethodologyStrings.heroDescription(isArabic),
            style: AppStyles.small.copyWith(
              color: colors.onBackground.withValues(alpha: 0.88),
              height: 1.75,
            ),
          ),
          const SizedBox(height: 16),
          _PipelineStepRow(
            number: '1',
            title: GradingMethodologyStrings.step1Title(isArabic),
            body: GradingMethodologyStrings.step1Body(isArabic),
            accent: colors.gradeSahih,
          ),
          const SizedBox(height: 10),
          _PipelineStepRow(
            number: '2',
            title: GradingMethodologyStrings.step2Title(isArabic),
            body: GradingMethodologyStrings.step2Body(isArabic),
            accent: colors.primary,
          ),
          const SizedBox(height: 10),
          _PipelineStepRow(
            number: '3',
            title: GradingMethodologyStrings.step3Title(isArabic),
            body: GradingMethodologyStrings.step3Body(isArabic),
            accent: colors.gradeHasan,
          ),
        ],
      ),
    );
  }
}

class _PipelineStepRow extends StatelessWidget {
  const _PipelineStepRow({
    required this.number,
    required this.title,
    required this.body,
    required this.accent,
  });

  final String number;
  final String title;
  final String body;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: isDark ? 0.65 : 0.9),
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.3 : 0.18),
          width: 0.8,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: isDark ? 0.24 : 0.14),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: AppStyles.xSmall.bold.copyWith(color: accent),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppStyles.small.bold.copyWith(
                    color: colors.onBackground,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: AppStyles.xSmall.copyWith(
                    color: colors.natural,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
