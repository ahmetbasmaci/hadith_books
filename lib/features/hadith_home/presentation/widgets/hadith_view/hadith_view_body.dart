import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

class HadithViewBody extends StatelessWidget {
  const HadithViewBody({
    super.key,
    required this.hadithBooksEnum,
    required this.hadithBookEntity,
    required this.chapterId,
    required this.isTempData,
  });

  final HadithBooksEnum hadithBooksEnum;
  final HadithBookEntity hadithBookEntity;
  final int chapterId;
  final bool isTempData;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    final currentChapter = hadithBookEntity.chapters.firstWhere(
      (c) => c.id == chapterId,
      orElse: () => ChapterEntity.empty(),
    );
    final chapterTitle = HadithLocalizationHelper.getChapterTitle(currentChapter);

    void openChaptersEndDrawer() {
      context.read<HadithViewCubit>().scaffoldKey.currentState?.openEndDrawer();
    }

    return Scaffold(
      key: context.read<HadithViewCubit>().scaffoldKey,
      endDrawer: HadithViewDrawer(hadithBooksEnum: hadithBooksEnum),
      endDrawerEnableOpenDragGesture: !isTempData,
      drawerDragStartBehavior: DragStartBehavior.down,
      drawerEdgeDragWidth: 48.0,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: colors.natural.withValues(alpha: 0.16),
                    width: 0.7,
                  ),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Skeleton.keep(child: AppBackBtn()),
                  const SizedBox(width: 2),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: isTempData ? null : openChaptersEndDrawer,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              HadithLocalizationHelper.getBookName(hadithBookEntity),
                              style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (!isTempData && chapterTitle.isNotEmpty)
                              Text(
                                chapterTitle,
                                style: AppStyles.xSmall.copyWith(color: colors.natural, fontSize: 11),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Skeleton.keep(
                    child: IconButton(
                      tooltip: ReadingStrings.chaptersIndexTitle(isArabic),
                      onPressed: isTempData ? null : openChaptersEndDrawer,
                      icon: Icon(Icons.menu_rounded, size: 22, color: colors.onBackground),
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    ),
                  ),
                  Skeleton.keep(
                    child: HadithViewPopupButton(
                      showFontSizeOption: true,
                      shoHadithViewTypeOption: false,
                      bookId: hadithBooksEnum.bookId,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: HadithViewBodyPageView(
                isTempData: isTempData,
                hadithBookEntity: hadithBookEntity,
                chapterId: chapterId,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
