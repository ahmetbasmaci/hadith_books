import 'package:flutter/material.dart';
import 'package:hadith_books/features/features.dart';
import 'package:hadith_books/src/app_router.dart';

import '../../../../../core/core.dart';

class DrawerHadithHeaderPart extends StatelessWidget {
  const DrawerHadithHeaderPart({super.key, required this.hadithBookFullModel});

  final HadithBookFullModel hadithBookFullModel;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;
    final book = hadithBookFullModel.hadithBook;
    final bookEnum = HadithBooksEnum.fromBookId(book.id) ?? HadithBooksEnum.bukhari;
    final title = HadithLocalizationHelper.getBookName(book);
    final autherName = HadithLocalizationHelper.getBookAuther(hadithBookFullModel.auther);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
            width: 0.8,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 66,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(bookEnum.bookImage, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppStyles.normal.bold.copyWith(color: colors.onBackground, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (autherName.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        autherName,
                        style: AppStyles.xSmall.copyWith(color: colors.natural),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      '${HomeStrings.chaptersShort(book.chapters.length, isArabic)} • ${HomeStrings.hadithsShort(book.metadata.length, isArabic)}',
                      style: AppStyles.xSmall.bold.copyWith(color: colors.primary, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Material(
            color: colors.background,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                // Close EndDrawer synchronously before pushing AutherPage
                Scaffold.maybeOf(context)?.closeEndDrawer();
                NavigatorHelper.pushNamed(
                  AppRoutes.autherPage,
                  arguments: {'bookId': '${book.id}'},
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
                    width: 0.7,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 16, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ReadingStrings.bookAndImamLink(isArabic),
                        style: AppStyles.xSmall.bold.copyWith(color: colors.onBackground),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, size: 13, color: colors.natural),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
