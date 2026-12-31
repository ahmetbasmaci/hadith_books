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
        final fg = downloaded ? colors.primary : colors.onBackground.withValues(alpha: 0.72);
        final borderColor = downloaded
            ? colors.primary.withValues(alpha: isDark ? 0.42 : 0.35)
            : colors.natural.withValues(alpha: isDark ? 0.28 : 0.24);

        return Material(
          color: downloaded
              ? colors.primary.withValues(alpha: isDark ? 0.14 : 0.07)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => SharhBottomSheet.show(context, bookId: bookId, hadithId: hadithId),
            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                border: Border.all(color: borderColor, width: 0.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_stories_outlined,
                    size: 16,
                    color: fg,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isArabic ? 'الشرح' : 'Sharh',
                    style: AppStyles.xSmall.bold.copyWith(color: fg, height: 1.25),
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
