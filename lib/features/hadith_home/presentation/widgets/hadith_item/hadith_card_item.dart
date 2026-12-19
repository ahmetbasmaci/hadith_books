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
    final borderRadius = isPageView ? null : BorderRadius.circular(AppSizes.smallBorderRadius);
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
            padding: _getContainerPadding(),
            child: child,
          ),
        ),
      ),
    );
  }

  EdgeInsets? _getContainerMargin() {
    return isPageView
        ? null
        : EdgeInsets.only(
            left: AppSizes.smallScreenPadding * 2,
            right: AppSizes.smallScreenPadding * 2,
            bottom: isPageView ? 0 : AppSizes.screenPadding,
            top: isPageView
                ? 0
                : index == 0
                    ? AppSizes.screenPadding
                    : 0,
          );
  }

  EdgeInsets _getContainerPadding() {
    return EdgeInsets.all(AppSizes.screenPadding);
  }

  BoxDecoration _getContainerDecoration(BuildContext context, BorderRadius? borderRadius) {
    return BoxDecoration(
      color: context.themeColors.surface,
      borderRadius: borderRadius,
      boxShadow: isPageView ? null : [AppShadows.hadithCard],
      border: Border(
        top: BorderSide(color: context.themeColors.natural.withOpacity(0.45)),
        left: isPageView ? BorderSide.none : BorderSide(color: context.themeColors.natural.withOpacity(0.45)),
        right: isPageView ? BorderSide.none : BorderSide(color: context.themeColors.natural.withOpacity(0.45)),
        bottom: isPageView ? BorderSide.none : BorderSide(color: context.themeColors.natural.withOpacity(0.45)),
      ),
    );
  }

  Widget _buildBody(BuildContext context, {ScrollController? scrollController}) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCardHeaderPart(context),
        if (isPageView || searchText.isEmpty) _buildBookAndChapterNames(context, false),
        const Divider(endIndent: 25, indent: 25),
        _buildAuthor(context),
        _buildHadithContent(),
      ],
    );

    if (!isPageView) return column;

    return SingleChildScrollView(
      controller: scrollController,
      physics: _getScrollPhysics(),
      child: column,
    );
  }

  Widget _buildCardHeaderPart(BuildContext context) {
    return searchText.isNotEmpty && !isSearchedItemView
        ? _buildBookAndChapterNames(context, true)
        : Row(
            children: [
              if (!isTempData) HadithCountWidget(index: index, hadithId: hadith.id, searchText: searchText),
              const Spacer(),
              FavoriteButton(hadith: hadith, afterPressed: afterFavoritePressed),
              CopyButton(content: HadithLocalizationHelper.getHadithCopyText(hadithBookEntity, hadith)),
              ShareButton(content: HadithLocalizationHelper.getHadithCopyText(hadithBookEntity, hadith)),
            ],
          );
  }

  Widget _buildAuthor(BuildContext context) {
    return context.isArabicLang ? const SizedBox() : Text(hadith.english.narrator, style: AppStyles.normal.bold);
  }

  Padding _buildHadithContent() {
    return Padding(
      padding: EdgeInsets.only(top: AppSizes.mediumSpace),
      child: BlocBuilder<ChangeHadithFontStyleCubit, ChangeHadithFontStyleState>(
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
      ),
    );
  }

  Widget _buildBookAndChapterNames(BuildContext context, bool includeHadithCount) {
    final chapterTitle = HadithLocalizationHelper.getChapterTitle(
      hadithBookEntity.chapters.firstWhere(
        (element) => element.id == hadith.chapterId,
        orElse: () => ChapterEntity.tempData(),
      ),
    );

    return Row(
      children: <Widget>[
        if (!isTempData && includeHadithCount)
          HadithCountWidget(index: index, hadithId: hadith.id, searchText: searchText),
        Text(
          '${HadithLocalizationHelper.getBookName(hadithBookEntity)} - ',
          style: AppStyles.normal.bold,
        ),
        Expanded(
          child: Text(
            chapterTitle,
            style: AppStyles.small.bold.natural,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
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
