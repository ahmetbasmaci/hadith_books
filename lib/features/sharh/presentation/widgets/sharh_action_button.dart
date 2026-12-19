import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../cubit/sharh_cubit.dart';
import 'sharh_bottom_sheet.dart';

class SharhActionButton extends StatelessWidget {
  const SharhActionButton({
    super.key,
    required this.bookId,
    required this.hadithId,
  });

  final int bookId;
  final int hadithId;

  @override
  Widget build(BuildContext context) {
    if (!SharhConfig.hasSharhForBook(bookId)) {
      return const SizedBox.shrink();
    }

    final colors = context.themeColors;
    final isDark = context.isDark;
    final isArabic = context.isArabicLang;

    return BlocBuilder<SharhCubit, SharhState>(
      buildWhen: (prev, curr) => prev.isDownloaded(bookId) != curr.isDownloaded(bookId),
      builder: (context, state) {
        final downloaded = state.isDownloaded(bookId);
        final accent = downloaded ? colors.primary : colors.secondary;

        return Material(
          color: accent.withValues(alpha: isDark ? 0.18 : 0.1),
          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => SharhBottomSheet.show(context, bookId: bookId, hadithId: hadithId),
            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
            child: Container(
              height: 40,
              padding: EdgeInsets.symmetric(horizontal: AppSizes.smallSpace + 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                border: Border.all(
                  color: accent.withValues(alpha: downloaded ? 0.38 : 0.22),
                  width: 0.9,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    downloaded ? Icons.auto_stories_rounded : Icons.menu_book_outlined,
                    size: 17,
                    color: accent,
                  ),
                  SizedBox(width: 6),
                  Text(
                    isArabic ? 'الشرح' : 'Sharh',
                    style: AppStyles.xSmall.bold.copyWith(color: accent, height: 1.3),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
