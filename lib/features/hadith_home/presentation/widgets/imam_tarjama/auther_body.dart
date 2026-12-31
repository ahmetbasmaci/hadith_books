import 'package:flutter/material.dart';

import '../../../../../core/core.dart';

/// Editorial multi-paragraph body used inside the redesigned Book Info & Imam Biography page.
class AutherBody extends StatelessWidget {
  const AutherBody({
    super.key,
    required this.sectionTitle,
    required this.content,
    this.topCard,
    this.bottomCard,
  });

  final String sectionTitle;
  final String content;
  final Widget? topCard;
  final Widget? bottomCard;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final isWide = ResponsiveManager.isTablet(context);
    final paragraphs = content
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList(growable: false);

    final listContent = ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        if (topCard != null) ...[
          topCard!,
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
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
                  Container(
                    width: 3,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sectionTitle,
                      style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                    ),
                  ),
                ],
              ),
              Divider(
                height: 20,
                thickness: 0.7,
                color: colors.natural.withValues(alpha: 0.16),
              ),
              SelectionArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < paragraphs.length; i++) ...[
                      Text(
                        paragraphs[i],
                        textAlign: TextAlign.justify,
                        style: AppStyles.normal.copyWith(
                          color: colors.onBackground.withValues(alpha: 0.92),
                          height: 1.85,
                        ),
                      ),
                      if (i < paragraphs.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (bottomCard != null) ...[
          const SizedBox(height: 12),
          bottomCard!,
        ],
      ],
    );

    if (!isWide) return listContent;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
        child: listContent,
      ),
    );
  }
}
