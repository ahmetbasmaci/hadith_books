import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  Future<void> _showJumpToHadithDialog(BuildContext context) async {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final controller = TextEditingController();
    final cubit = context.read<HadithViewCubit>();

    final target = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          isArabic ? 'انتقال إلى رقم الحديث' : 'Jump to Hadith #',
          style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            hintText: isArabic
                ? 'أدخل رقم الحديث (1 - ${hadithBookEntity.metadata.length})'
                : 'Enter number (1 - ${hadithBookEntity.metadata.length})',
            filled: true,
            fillColor: colors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onSubmitted: (val) {
            final parsed = int.tryParse(val.trim());
            Navigator.of(ctx).pop(parsed);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              Navigator.of(ctx).pop(parsed);
            },
            child: Text(isArabic ? 'انتقال' : 'Go'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (target != null && target > 0 && context.mounted) {
      cubit.jumpToHadithNumber(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final currentChapter = hadithBookEntity.chapters.firstWhere(
      (c) => c.id == chapterId,
      orElse: () => ChapterEntity.empty(),
    );
    final chapterTitle = HadithLocalizationHelper.getChapterTitle(currentChapter);

    return Scaffold(
      key: context.read<HadithViewCubit>().scaffoldKey,
      drawer: HadithViewDrawer(hadithBooksEnum: hadithBooksEnum),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.xsmallSpace, vertical: AppSizes.xsmallSpace),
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
                  Skeleton.shade(
                    child: IconButton(
                      tooltip: context.isArabicLang ? 'فهرس الأبواب' : 'Chapters',
                      onPressed: () => context.read<HadithViewCubit>().scaffoldKey.currentState?.openDrawer(),
                      icon: AppIcons.menu,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    ),
                  ),
                  SizedBox(width: AppSizes.xsmallSpace),
                  Expanded(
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
                  if (context.isArabicLang) const Skeleton.keep(child: SanadToggleChip()),
                  if (!isTempData)
                    Skeleton.shade(
                      child: IconButton(
                        tooltip: context.isArabicLang ? 'انتقال لرقم الحديث' : 'Jump to Hadith #',
                        onPressed: () => _showJumpToHadithDialog(context),
                        icon: Icon(Icons.pin_outlined, size: 20, color: colors.secondary),
                        constraints: const BoxConstraints(minWidth: 38, minHeight: 40),
                      ),
                    ),
                  Skeleton.shade(child: SearchBtn(hadithBookEntity: hadithBookEntity)),
                  Skeleton.keep(
                    child: HadithViewPopupButton(
                      showFontSizeOption: true,
                      shoHadithViewTypeOption: true,
                      bookId: hadithBooksEnum.bookId,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<ChangeHadithViewTypeCubit, ChangeHadithViewTypeState>(
                builder: (context, state) {
                  return state.hadithViewTypeEnum == HadithViewTypeEnum.scrolllable
                      ? OpacityLayer(
                          useTopOpacityContainer: true,
                          useBottomOpacityContainer: false,
                          useBottomnavigationBarMargin: false,
                          child: HadithViewBodyCards(
                            isTempData: isTempData,
                            hadithBookEntity: hadithBookEntity,
                            chapterId: chapterId,
                          ),
                        )
                      : HadithViewBodyPageView(
                          isTempData: isTempData,
                          hadithBookEntity: hadithBookEntity,
                          chapterId: chapterId,
                        );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
