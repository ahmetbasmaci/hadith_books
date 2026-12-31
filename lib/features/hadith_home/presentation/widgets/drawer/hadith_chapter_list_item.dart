import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';

import '../../../../features.dart';

class HadithChapterListItem extends StatelessWidget {
  const HadithChapterListItem({
    super.key,
    required this.hadithBooksEnum,
    required this.hadithBookFullModel,
    required this.selectedChapterId,
    required this.index,
    this.chapterHadiths,
    this.babs = const [],
    this.isExpanded = false,
    this.onToggleExpand,
  });

  final HadithBooksEnum hadithBooksEnum;
  final HadithBookFullModel hadithBookFullModel;
  final int selectedChapterId;
  final int index;
  final List<HadithEntity>? chapterHadiths;
  final List<ChapterBabGroup> babs;
  final bool isExpanded;
  final VoidCallback? onToggleExpand;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;
    final book = hadithBookFullModel.hadithBook;
    final chapter = book.chapters[index];
    final chId = chapter.id;

    final list = chapterHadiths ??
        book.hadiths.where((x) => x.chapterId == chId).toList(growable: false);
    if (list.isEmpty) return const SizedBox.shrink();

    final title = HadithLocalizationHelper.getChapterTitle(chapter);
    final isSelected = selectedChapterId == chId;
    final isCompleted = selectedChapterId > chId;
    final hasBabs = babs.isNotEmpty;

    int? activeHadithId;
    double progress = 0.0;
    if (isCompleted) {
      progress = 1.0;
    } else if (isSelected) {
      final viewState = context.read<HadithViewCubit>().state;
      if (viewState is HadithViewLoaded &&
          viewState.pageIndex >= 0 &&
          viewState.pageIndex < book.hadiths.length) {
        activeHadithId = book.hadiths[viewState.pageIndex].id;
        final localPos = list.indexWhere((h) => h.id == activeHadithId);
        progress = localPos >= 0
            ? ((localPos + 1) / list.length).clamp(0.0, 1.0)
            : 0.0;
      }
    }

    final radius = BorderRadius.circular(14);
    final cardBg = isSelected
        ? colors.primary.withValues(alpha: isDark ? 0.14 : 0.07)
        : colors.surface;
    final cardBorder = isSelected || isExpanded
        ? colors.primary.withValues(alpha: isDark ? 0.44 : 0.36)
        : colors.natural.withValues(alpha: isDark ? 0.18 : 0.14);

    final badgeBg = isSelected
        ? colors.primary
        : isCompleted
            ? colors.success.withValues(alpha: isDark ? 0.2 : 0.14)
            : colors.background;

    final metaSubtitle = hasBabs
        ? '${ReadingStrings.babsShort(babs.length, isArabic)} • ${HomeStrings.hadithsShort(list.length, isArabic)}'
        : '${HomeStrings.hadithsShort(list.length, isArabic)} • #${list.first.id}–#${list.last.id}';

    final showLeadingStartRow = hasBabs && list.first.id < babs.first.firstHadithId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: radius,
          border: Border.all(
            color: cardBorder,
            width: isSelected || isExpanded ? 1.0 : 0.7,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Main Chapter (كتاب) Header Row
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (hasBabs && onToggleExpand != null) {
                    onToggleExpand!();
                  } else {
                    HapticFeedback.selectionClick();
                    context.read<HadithViewCubit>().updateSelectedChapter(chId, true);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Tapping the numbered badge directly opens the start of this chapter
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          context.read<HadithViewCubit>().updateSelectedChapter(chId, true);
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: isCompleted
                              ? Icon(Icons.check_rounded, size: 18, color: colors.success)
                              : Text(
                                  '$chId',
                                  style: AppStyles.xSmall.bold.copyWith(
                                    color: isSelected ? Colors.white : colors.onBackground,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppStyles.small.copyWith(
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: isSelected ? colors.primary : colors.onBackground,
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              metaSubtitle,
                              style: AppStyles.xSmall.copyWith(
                                color: colors.natural,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (isSelected) ...[
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 4,
                                        backgroundColor: colors.primary.withValues(alpha: 0.16),
                                        valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${(progress * 100).round()}%',
                                    style: AppStyles.xSmall.bold.copyWith(
                                      color: colors.primary,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (hasBabs) ...[
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 22,
                            color: isSelected || isExpanded ? colors.primary : colors.natural,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Expandable Sub-Chapters (الأبواب) List (collapsed by default!)
            if (hasBabs && isExpanded) ...[
              Divider(
                height: 1,
                thickness: 0.7,
                color: colors.natural.withValues(alpha: 0.16),
              ),
              Container(
                color: colors.background.withValues(alpha: isDark ? 0.55 : 0.65),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showLeadingStartRow)
                      _BabListTile(
                        title: ReadingStrings.openChapterStart(isArabic),
                        firstHadithId: list.first.id,
                        count: null,
                        isActive: activeHadithId != null && activeHadithId < babs.first.firstHadithId,
                        isLast: false,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          context.read<HadithViewCubit>().updateSelectedChapter(chId, true);
                        },
                      ),
                    for (int i = 0; i < babs.length; i++)
                      _BabListTile(
                        title: babs[i].title(isArabic),
                        firstHadithId: babs[i].firstHadithId,
                        count: babs[i].count,
                        isActive: activeHadithId != null &&
                            activeHadithId >= babs[i].firstHadithId &&
                            activeHadithId <= babs[i].lastHadithId,
                        isLast: i == babs.length - 1,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          context.read<HadithViewCubit>().jumpToHadithFromDrawer(babs[i].firstHadithId);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BabListTile extends StatelessWidget {
  const _BabListTile({
    required this.title,
    required this.firstHadithId,
    required this.count,
    required this.isActive,
    required this.isLast,
    required this.onTap,
  });

  final String title;
  final int firstHadithId;
  final int? count;
  final bool isActive;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: isActive
              ? colors.primary.withValues(alpha: isDark ? 0.16 : 0.08)
              : Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 9, 12, 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isActive ? colors.primary : colors.natural.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: AppStyles.xSmall.copyWith(
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                        color: isActive
                            ? colors.primary
                            : colors.onBackground.withValues(alpha: 0.88),
                        height: 1.45,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '#$firstHadithId',
                    style: AppStyles.xSmall.copyWith(
                      color: isActive ? colors.primary : colors.natural,
                      fontSize: 10.5,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 32,
            endIndent: 12,
            thickness: 0.5,
            color: colors.natural.withValues(alpha: 0.14),
          ),
      ],
    );
  }
}
