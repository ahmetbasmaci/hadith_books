import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/src/app_router.dart';

import '../../../../features.dart';

class HadithCardItem extends StatelessWidget {
  const HadithCardItem({
    super.key,
    required this.index,
    required this.hadith,
    required this.hadithBookEntity,
    required this.isPageView,
    bool? showBookTitle,
    this.searchText = '',
    this.highlightTerms,
    this.afterFavoritePressed,
    this.isSearchedItemView = false,
    this.showFolderAction = false,
    this.onBeforeOpen,
  })  : showBookTitle = showBookTitle ?? false,
        isTempData = false;

  HadithCardItem.tempData({super.key, required this.isPageView})
      : index = 0,
        hadith = HadithEntity.tempData(longText: isPageView),
        hadithBookEntity = HadithBookEntity.tempData(),
        showBookTitle = false,
        searchText = '',
        highlightTerms = null,
        afterFavoritePressed = null,
        isSearchedItemView = false,
        showFolderAction = false,
        onBeforeOpen = null,
        isTempData = true;

  final int index;
  final HadithEntity hadith;
  final HadithBookEntity hadithBookEntity;
  final bool showBookTitle;
  final String searchText;
  final List<String>? highlightTerms;
  final Function(bool isFavorite)? afterFavoritePressed;
  final bool isTempData;
  final bool isPageView;
  final bool isSearchedItemView;
  final bool showFolderAction;
  final VoidCallback? onBeforeOpen;

  @override
  Widget build(BuildContext context) {
    if (isPageView && !isTempData) {
      return _PageViewScrollableCard(
        childBuilder: (controller) => _buildContainer(
          context,
          child: _buildBody(context, scrollController: controller),
        ),
      );
    }

    return _buildContainer(
      context,
      child: _buildBody(context),
    );
  }

  ScrollPhysics _getScrollPhysics() {
    return (isTempData || !isPageView) ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics();
  }

  Widget _buildContainer(BuildContext context, {required Widget child}) {
    final borderRadius = isPageView ? null : BorderRadius.circular(AppSizes.smallBorderRadius + 4);
    final isSearchCard = searchText.isNotEmpty && !isSearchedItemView && !isPageView;

    return Container(
      margin: _getContainerMargin(),
      decoration: _getContainerDecoration(context, borderRadius),
      height: isPageView && !isTempData ? context.height : null,
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: borderRadius != null ? Clip.antiAlias : Clip.none,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: isPageView || searchText.isEmpty
              ? null
              : () {
                  onBeforeOpen?.call();
                  NavigatorHelper.pushNamed(
                    AppRoutes.searchedHadithViewPage,
                    extra: {
                      'hadith': hadith.toJson(),
                      'searchText': searchText,
                      'highlightTerms': highlightTerms,
                    },
                  );
                },
          child: Padding(
            padding: EdgeInsets.all(isSearchCard ? AppSizes.screenPadding : AppSizes.screenPadding),
            child: child,
          ),
        ),
      ),
    );
  }

  EdgeInsets? _getContainerMargin() {
    if (isPageView) return null;
    return EdgeInsets.only(
      left: AppSizes.screenPadding,
      right: AppSizes.screenPadding,
      bottom: AppSizes.mediumSpace + 2,
      top: index == 0 ? AppSizes.smallSpace : 0,
    );
  }

  BoxDecoration _getContainerDecoration(BuildContext context, BorderRadius? borderRadius) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    return BoxDecoration(
      color: colors.surface,
      borderRadius: borderRadius,
      boxShadow: isPageView
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
      border: Border(
        top: BorderSide(color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16), width: 0.8),
        left: isPageView ? BorderSide.none : BorderSide(color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16), width: 0.8),
        right: isPageView ? BorderSide.none : BorderSide(color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16), width: 0.8),
        bottom: isPageView ? BorderSide.none : BorderSide(color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16), width: 0.8),
      ),
    );
  }

  Widget _buildBody(BuildContext context, {ScrollController? scrollController}) {
    final isSearchCard = searchText.isNotEmpty && !isSearchedItemView && !isPageView;

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSearchCard) ...[
          _buildSearchCardHeader(context),
          Divider(
            height: AppSizes.largeSpace + 4,
            thickness: 0.7,
            color: context.themeColors.natural.withValues(alpha: 0.2),
          ),
          _buildAuthor(context),
          _buildHadithContent(),
          SizedBox(height: AppSizes.mediumSpace),
          _buildSearchCardFooter(context),
        ] else ...[
          _buildCardHeaderPart(context),
          SizedBox(height: AppSizes.smallSpace),
          _buildBookAndChapterNames(context),
          Divider(
            height: AppSizes.largeSpace + 4,
            thickness: 0.7,
            color: context.themeColors.natural.withValues(alpha: 0.2),
          ),
          _buildAuthor(context),
          _buildHadithContent(),
          if (!isTempData)
            InlineHadithNoteCard(
              bookId: hadith.bookId,
              hadithId: hadith.id,
            ),
          if (!isTempData && SharhConfig.hasSharhForBook(hadith.bookId))
            InlineHadithSharhSection(
              key: ValueKey('sharh_${hadith.bookId}_${hadith.id}'),
              bookId: hadith.bookId,
              hadithId: hadith.id,
              isFullPage: isPageView || isSearchedItemView,
            ),
          if (isPageView) SizedBox(height: AppSizes.xxLargeSpace),
        ],
      ],
    );

    if (!isPageView) return column;

    return SingleChildScrollView(
      controller: scrollController,
      physics: _getScrollPhysics(),
      child: column,
    );
  }

  Widget _buildSearchCardHeader(BuildContext context) {
    final colors = context.themeColors;
    final chapterTitle = HadithLocalizationHelper.getChapterTitle(
      hadithBookEntity.chapters.firstWhere(
        (element) => element.id == hadith.chapterId,
        orElse: () => ChapterEntity.empty(),
      ),
    );
    final babTitle = isTempData
        ? ''
        : HadithLocalizationHelper.getBabTitleForHadith(
            hadith,
            chapterTitle: chapterTitle,
          );
    final subtitleParts = <String>[
      if (chapterTitle.isNotEmpty) chapterTitle,
      if (babTitle.isNotEmpty) babTitle,
    ];
    final combinedSubtitle = subtitleParts.join(' - ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.smallSpace + 2,
                vertical: AppSizes.xsmallSpace - 1,
              ),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: context.isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
              ),
              child: Text(
                HadithLocalizationHelper.getBookName(hadithBookEntity),
                style: AppStyles.xSmall.bold.copyWith(color: colors.primary, height: 1.3),
              ),
            ),
            const Spacer(),
            if (!isTempData) ...[
              HadithGradeBadge(
                bookId: hadith.bookId,
                hadithId: hadith.id,
                arabicText: hadith.arabic,
                gradeCode: hadith.gradeCode,
                scholarCode: hadith.scholarCode,
              ),
              const SizedBox(width: 6),
              HadithCountWidget(index: index, hadithId: hadith.id, searchText: searchText),
            ],
          ],
        ),
        if (combinedSubtitle.isNotEmpty) ...[
          SizedBox(height: AppSizes.xsmallSpace + 2),
          Text(
            combinedSubtitle,
            style: AppStyles.small.copyWith(color: colors.natural, height: 1.45),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildSearchCardFooter(BuildContext context) {
    final colors = context.themeColors;
    return Row(
      children: [
        if (!isTempData) ...[
          SharhActionButton(bookId: hadith.bookId, hadithId: hadith.id),
          if (SharhConfig.hasSharhForBook(hadith.bookId)) HorizontalSpace.small(),
        ],
        FavoriteButton(hadith: hadith, afterPressed: afterFavoritePressed),
        const SizedBox(width: 6),
        if (!isTempData) ...[
          HadithNoteButton(bookId: hadith.bookId, hadithId: hadith.id),
          const SizedBox(width: 6),
        ],
        CopyButton(content: HadithLocalizationHelper.getHadithCopyText(hadithBookEntity, hadith)),
        const SizedBox(width: 6),
        ShareButton(
          content: HadithLocalizationHelper.getHadithCopyText(hadithBookEntity, hadith),
          hadith: isTempData ? null : hadith,
          hadithBookEntity: isTempData ? null : hadithBookEntity,
        ),
        const Spacer(),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.isArabicLang ? 'عرض' : 'Open',
              style: AppStyles.xSmall.bold.copyWith(color: colors.secondary),
            ),
            SizedBox(width: AppSizes.xsmallSpace),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: colors.secondary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCardHeaderPart(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    return Row(
      children: [
        if (!isTempData) HadithCountWidget(index: index, hadithId: hadith.id, searchText: searchText),
        if (!isTempData) ...[
          const SizedBox(width: 6),
          HadithGradeBadge(
            bookId: hadith.bookId,
            hadithId: hadith.id,
            arabicText: hadith.arabic,
            gradeCode: hadith.gradeCode,
            scholarCode: hadith.scholarCode,
          ),
        ],
        const Spacer(),
        if (showFolderAction && !isTempData) ...[
          Tooltip(
            message: FavoritesNotesStrings.folderTooltip(isArabic),
            child: AnimatedIconParent(
              color: colors.primary,
              onPressed: () => AssignFolderBottomSheet.show(
                context,
                bookId: hadith.bookId,
                hadithId: hadith.id,
              ),
              child: AppIcons.folderIcon(color: colors.primary),
            ),
          ),
          const SizedBox(width: 6),
        ],
        FavoriteButton(hadith: hadith, afterPressed: afterFavoritePressed),
        const SizedBox(width: 6),
        if (!isTempData) ...[
          HadithNoteButton(bookId: hadith.bookId, hadithId: hadith.id),
          const SizedBox(width: 6),
        ],
        CopyButton(content: HadithLocalizationHelper.getHadithCopyText(hadithBookEntity, hadith)),
        const SizedBox(width: 6),
        ShareButton(
          content: HadithLocalizationHelper.getHadithCopyText(hadithBookEntity, hadith),
          hadith: isTempData ? null : hadith,
          hadithBookEntity: isTempData ? null : hadithBookEntity,
        ),
      ],
    );
  }

  Widget _buildAuthor(BuildContext context) {
    if (context.isArabicLang || hadith.english.narrator.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(bottom: AppSizes.smallSpace),
      child: Text(
        hadith.english.narrator,
        style: AppStyles.small.bold.copyWith(color: context.themeColors.secondary, height: 1.5),
      ),
    );
  }

  Widget _buildHadithContent() {
    return BlocBuilder<ChangeHadithFontStyleCubit, ChangeHadithFontStyleState>(
      builder: (context, fontState) {
        return BlocBuilder<ChangeFontSizeSliderCubit, ChangeFontSizeSliderState>(
          builder: (context, sizeState) {
            return isTempData
                ? Text(HadithLocalizationHelper.getHadithText(hadith))
                : HadithContent(
                    content: HadithLocalizationHelper.getHadithText(hadith),
                    searchText: searchText,
                    highlightTerms: highlightTerms,
                    useReadMoreProp: !isPageView && searchText.isEmpty,
                    useSelectible: isPageView || searchText.isEmpty,
                    isPageView: isPageView,
                  );
          },
        );
      },
    );
  }

  Widget _buildBookAndChapterNames(BuildContext context) {
    final colors = context.themeColors;
    final chapterTitle = HadithLocalizationHelper.getChapterTitle(
      hadithBookEntity.chapters.firstWhere(
        (element) => element.id == hadith.chapterId,
        orElse: () => ChapterEntity.empty(),
      ),
    );
    final babTitle = isTempData
        ? ''
        : HadithLocalizationHelper.getBabTitleForHadith(
            hadith,
            chapterTitle: chapterTitle,
          );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: HadithLocalizationHelper.getBookName(hadithBookEntity),
            style: AppStyles.small.bold.copyWith(color: colors.primary, height: 1.45),
          ),
          if (chapterTitle.isNotEmpty) ...[
            TextSpan(
              text: ' - ',
              style: AppStyles.small.copyWith(color: colors.natural, height: 1.45),
            ),
            TextSpan(
              text: chapterTitle,
              style: AppStyles.small.copyWith(
                color: colors.onBackground.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ],
          if (babTitle.isNotEmpty) ...[
            TextSpan(
              text: ' - ',
              style: AppStyles.small.copyWith(color: colors.natural, height: 1.45),
            ),
            TextSpan(
              text: babTitle,
              style: AppStyles.small.copyWith(color: colors.secondary, height: 1.45),
            ),
          ],
        ],
      ),
    );
  }
}

class _PageViewScrollableCard extends StatefulWidget {
  const _PageViewScrollableCard({required this.childBuilder});
  final Widget Function(ScrollController controller) childBuilder;

  @override
  State<_PageViewScrollableCard> createState() => _PageViewScrollableCardState();
}

class _PageViewScrollableCardState extends State<_PageViewScrollableCard> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScrollbar(
      controller: _scrollController,
      child: widget.childBuilder(_scrollController),
    );
  }
}
