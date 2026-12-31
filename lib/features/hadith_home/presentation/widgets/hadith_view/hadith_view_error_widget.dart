import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

class HadithViewErrorWidget extends StatelessWidget {
  const HadithViewErrorWidget({super.key, required this.hadithBooksEnum});

  final HadithBooksEnum hadithBooksEnum;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(color: colors.natural.withValues(alpha: 0.16), width: 0.7),
                ),
              ),
              child: Row(
                children: [
                  const AppBackBtn(),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      hadithBooksEnum.bookName,
                      style: AppStyles.normal.bold.copyWith(color: colors.onBackground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: colors.natural.withValues(alpha: isDark ? 0.24 : 0.16),
                          ),
                        ),
                        child: Icon(Icons.menu_book_outlined, size: 30, color: colors.error),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        ReadingStrings.loadBookFailedTitle(isArabic),
                        style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        ReadingStrings.loadBookFailedSubtitle(isArabic),
                        style: AppStyles.small.copyWith(color: colors.natural, height: 1.55),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => context.read<HadithViewCubit>().init(hadithBooksEnum),
                        icon: const Icon(Icons.refresh_rounded, size: 18, color: Colors.white),
                        label: Text(
                          ReadingStrings.retryLabel(isArabic),
                          style: AppStyles.small.bold.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
