import 'package:flutter/material.dart';

import '../../../../../core/core.dart';

class HadithCountWidget extends StatelessWidget {
  const HadithCountWidget({
    super.key,
    required this.index,
    required this.hadithId,
    required this.searchText,
  });

  final int index;
  final int hadithId;
  final String searchText;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final bool isMatchedWithSearch = searchText.isNotEmpty &&
        int.tryParse(searchText.toWesternDigits.trim()) == hadithId;

    final badgeColor = isMatchedWithSearch
        ? colors.primary.withValues(alpha: context.isDark ? 0.3 : 0.18)
        : colors.natural.withValues(alpha: context.isDark ? 0.2 : 0.12);
    final textColor = isMatchedWithSearch ? colors.primary : colors.onBackground;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.smallSpace + 2,
        vertical: AppSizes.xsmallSpace - 1,
      ),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
        border: isMatchedWithSearch
            ? Border.all(color: colors.primary.withValues(alpha: 0.4))
            : null,
      ),
      child: Text(
        '#$hadithId',
        style: AppStyles.xSmall.bold.copyWith(color: textColor, height: 1.3),
      ),
    );
  }
}
