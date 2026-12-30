import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/core.dart';
import '../../../../../src/src.dart';
import '../../../../features.dart';

class HadithBookItem extends StatelessWidget {
  const HadithBookItem({
    super.key,
    required this.hadithBooksEnum,
  });

  final HadithBooksEnum hadithBooksEnum;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final isArabic = context.isArabicLang;
    final lastReadId = context.read<HadithHomeCubit>().getLastReadedHadithId(hadithBooksEnum);
    final percent = lastReadId <= 0 ? 0.0 : (lastReadId / hadithBooksEnum.hadithsCount).clamp(0.0, 1.0);
    final progressColor = colors.progress(percent);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.natural.withValues(alpha: isDark ? 0.2 : 0.14),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 74,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                hadithBooksEnum.bookImage,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hadithBooksEnum.bookName,
                  style: AppStyles.normal.bold.copyWith(
                    color: colors.onBackground,
                    height: 1.35,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _metaPill(
                      context,
                      HomeStrings.chaptersShort(hadithBooksEnum.booksCount, isArabic),
                      colors.primary,
                    ),
                    _metaPill(
                      context,
                      HomeStrings.hadithsShort(hadithBooksEnum.hadithsCount, isArabic),
                      colors.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: percent,
                          minHeight: 5,
                          backgroundColor: colors.natural.withValues(alpha: 0.18),
                          valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${percent.percentPer100}%',
                      style: AppStyles.xSmall.bold.copyWith(color: progressColor, fontSize: 10.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            color: colors.secondary,
            onPressed: () {
              NavigatorHelper.pushNamed(
                AppRoutes.autherPage,
                arguments: {'bookId': '${hadithBooksEnum.bookId}'},
              );
            },
            icon: AppIcons.info,
          ),
        ],
      ),
    );
  }

  Widget _metaPill(BuildContext context, String label, Color accent) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.18 : 0.09),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppStyles.xSmall.copyWith(
          color: accent,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
      ),
    );
  }
}
