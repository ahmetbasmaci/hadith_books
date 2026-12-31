import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      final isWide = ResponsiveManager.isTablet(context);
      final colors = context.themeColors;
      final readingView = _ContinuousHadithPageLayout(
        key: ValueKey('page_${hadith.bookId}_${hadith.id}'),
        hadith: hadith,
        actionBar: _buildCardHeaderPart(context),
        breadcrumb: _buildBookAndChapterNames(context, maxLines: 2),
        hadithBody: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAuthor(context),
            _buildHadithContent(),
            InlineHadithNoteCard(
              bookId: hadith.bookId,
              hadithId: hadith.id,
            ),
          ],
        ),
      );

      return ColoredBox(
        color: colors.surface,
        child: isWide
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
                  child: readingView,
                ),
              )
            : readingView,
      );
    }

    return _buildCardContainer(
      context,
      child: _buildCardBody(context),
    );
  }

  Widget _buildCardContainer(BuildContext context, {required Widget child}) {
    final borderRadius = isPageView ? null : BorderRadius.circular(AppSizes.smallBorderRadius + 4);
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Container(
      margin: isPageView
          ? EdgeInsets.zero
          : EdgeInsets.fromLTRB(10, index == 0 ? 6 : 0, 10, 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: borderRadius,
        boxShadow: isPageView
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.045),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
        border: isPageView
            ? null
            : Border.all(
                color: colors.natural.withValues(alpha: isDark ? 0.2 : 0.14),
                width: 0.8,
              ),
      ),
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
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildCardBody(BuildContext context) {
    final isSearchCard = searchText.isNotEmpty && !isSearchedItemView && !isPageView;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSearchCard) ...[
          _buildSearchCardHeader(context),
          Divider(
            height: 16,
            thickness: 0.7,
            color: context.themeColors.natural.withValues(alpha: 0.18),
          ),
          _buildAuthor(context),
          _buildHadithContent(),
          const SizedBox(height: 10),
          _buildSearchCardFooter(context),
        ] else ...[
          _buildCardHeaderPart(context),
          const SizedBox(height: 4),
          _buildBookAndChapterNames(context),
          Divider(
            height: 16,
            thickness: 0.7,
            color: context.themeColors.natural.withValues(alpha: 0.18),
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
        ],
      ],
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
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: context.isDark ? 0.18 : 0.09),
                  borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                ),
                child: Text(
                  HadithLocalizationHelper.getBookName(hadithBookEntity),
                  style: AppStyles.xSmall.bold.copyWith(color: colors.primary, height: 1.3),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 6),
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
          const SizedBox(height: 5),
          Text(
            combinedSubtitle,
            style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.45),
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
          if (SharhConfig.hasSharhForBook(hadith.bookId)) const SizedBox(width: 4),
        ],
        FavoriteButton(hadith: hadith, afterPressed: afterFavoritePressed),
        if (!isTempData) HadithNoteButton(bookId: hadith.bookId, hadithId: hadith.id),
        CopyButton(content: HadithLocalizationHelper.getHadithCopyText(hadithBookEntity, hadith)),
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
              style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: colors.primary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCardHeaderPart(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final neutral = colors.onBackground.withValues(alpha: 0.68);
    return Row(
      children: [
        if (!isTempData)
          Flexible(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!isPageView || isSearchedItemView)
                  HadithCountWidget(index: index, hadithId: hadith.id, searchText: searchText),
                HadithGradeBadge(
                  bookId: hadith.bookId,
                  hadithId: hadith.id,
                  arabicText: hadith.arabic,
                  gradeCode: hadith.gradeCode,
                  scholarCode: hadith.scholarCode,
                ),
              ],
            ),
          ),
        const Spacer(),
        if (showFolderAction && !isTempData) ...[
          Tooltip(
            message: FavoritesNotesStrings.folderTooltip(isArabic),
            child: AnimatedIconParent(
              color: neutral,
              onPressed: () => AssignFolderBottomSheet.show(
                context,
                bookId: hadith.bookId,
                hadithId: hadith.id,
              ),
              child: AppIcons.folderIcon(color: neutral),
            ),
          ),
          const SizedBox(width: 6),
        ],
        if (isArabic && !isTempData) ...[
          const SanadToggleChip(compact: true),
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

  Widget _buildBookAndChapterNames(BuildContext context, {int? maxLines}) {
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
            style: AppStyles.xSmall.bold.copyWith(color: colors.primary, height: 1.45),
          ),
          if (chapterTitle.isNotEmpty) ...[
            TextSpan(
              text: ' • ',
              style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.45),
            ),
            TextSpan(
              text: chapterTitle,
              style: AppStyles.xSmall.copyWith(
                color: colors.onBackground.withValues(alpha: 0.78),
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ],
          if (babTitle.isNotEmpty) ...[
            TextSpan(
              text: ' • ',
              style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.45),
            ),
            TextSpan(
              text: babTitle,
              style: AppStyles.xSmall.copyWith(color: colors.secondary, height: 1.45),
            ),
          ],
        ],
      ),
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.visible,
    );
  }
}

/// Modern Continuous Editorial Reading Layout (HadeethEnc style):
/// - Pinned header chrome outside scroll (actions, breadcrumb, and smart `الشرح ↓` / `الحديث ↑` jump pill)
/// - ONE natural vertical scroll: Hadith text at top, followed seamlessly by editorial Sharh section below.
class _ContinuousHadithPageLayout extends StatefulWidget {
  const _ContinuousHadithPageLayout({
    super.key,
    required this.hadith,
    required this.actionBar,
    required this.breadcrumb,
    required this.hadithBody,
  });

  final HadithEntity hadith;
  final Widget actionBar;
  final Widget breadcrumb;
  final Widget hadithBody;

  @override
  State<_ContinuousHadithPageLayout> createState() => _ContinuousHadithPageLayoutState();
}

class _ContinuousHadithPageLayoutState extends State<_ContinuousHadithPageLayout> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _sharhSectionKey = GlobalKey();
  HadithSharhResult? _result;
  bool _isLoading = false;
  bool _isViewingSharh = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadSharh();
  }

  @override
  void didUpdateWidget(covariant _ContinuousHadithPageLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hadith.bookId != widget.hadith.bookId ||
        oldWidget.hadith.id != widget.hadith.id) {
      _isViewingSharh = false;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      _loadSharh();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted || !_scrollController.hasClients) return;
    final ctx = _sharhSectionKey.currentContext;
    if (ctx == null) return;
    final renderBox = ctx.findRenderObject();
    if (renderBox is! RenderBox || !renderBox.hasSize) return;

    final viewportBox = context.findRenderObject();
    if (viewportBox is! RenderBox) return;

    final offsetInView = renderBox.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
    final nowViewingSharh = offsetInView < 160 && _scrollController.offset > 60;
    if (nowViewingSharh != _isViewingSharh) {
      setState(() => _isViewingSharh = nowViewingSharh);
    }
  }

  Future<void> _jumpToSharh() async {
    HapticFeedback.selectionClick();
    final ctx = _sharhSectionKey.currentContext;
    if (ctx != null) {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
        alignment: 0.0,
      );
    }
  }

  Future<void> _jumpToTop() async {
    HapticFeedback.selectionClick();
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _loadSharh() async {
    if (!SharhConfig.hasSharhForBook(widget.hadith.bookId)) return;
    final cubit = context.read<SharhCubit>();
    final cached = cubit.getCachedHadithSharh(widget.hadith.bookId, widget.hadith.id);
    if (cached != null) {
      if (mounted) {
        setState(() {
          _result = cached;
          _isLoading = false;
        });
      }
      return;
    }

    if (mounted) setState(() => _isLoading = true);
    final fetched = await cubit.getHadithSharh(widget.hadith.bookId, widget.hadith.id);
    if (!mounted) return;
    setState(() {
      _result = fetched;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = SharhConfig.byBookId(widget.hadith.bookId);
    final colors = context.themeColors;

    return BlocConsumer<SharhCubit, SharhState>(
      listenWhen: (prev, curr) =>
          config != null &&
          prev.isDownloaded(widget.hadith.bookId) != curr.isDownloaded(widget.hadith.bookId),
      listener: (context, _) => _loadSharh(),
      buildWhen: (prev, curr) =>
          config != null &&
          (prev.isDownloaded(widget.hadith.bookId) != curr.isDownloaded(widget.hadith.bookId) ||
              prev.downloadStatus(widget.hadith.bookId) != curr.downloadStatus(widget.hadith.bookId)),
      builder: (context, sharhState) {
        final hasSharhCatalog = config != null;
        final isDownloaded = hasSharhCatalog && sharhState.isDownloaded(widget.hadith.bookId);
        final downloadStatus = hasSharhCatalog ? sharhState.downloadStatus(widget.hadith.bookId) : null;
        final hasSharhText = isDownloaded && _result != null && _result!.hasSharhText;
        final showJumpPill = hasSharhCatalog && (hasSharhText || !isDownloaded);

        return Column(
          children: [
            // Pinned Header Chrome (OUTSIDE scroll)
            Container(
              color: colors.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 4),
                    child: widget.actionBar,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: widget.breadcrumb),
                        if (showJumpPill) ...[
                          const SizedBox(width: 8),
                          _buildQuickJumpPill(context),
                        ],
                      ],
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 0.7,
                    color: colors.natural.withValues(alpha: 0.16),
                  ),
                ],
              ),
            ),

            // ONE Single Natural Continuous Scroll (Hadith -> Sharh)
            Expanded(
              child: AppScrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                        child: widget.hadithBody,
                      ),
                      if (hasSharhCatalog)
                        KeyedSubtree(
                          key: _sharhSectionKey,
                          child: _buildSharhFlowSection(
                            context,
                            config: config,
                            isDownloaded: isDownloaded,
                            downloadStatus: downloadStatus,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickJumpPill(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;
    final goingUp = _isViewingSharh;

    return Material(
      color: goingUp
          ? colors.primary
          : colors.primary.withValues(alpha: isDark ? 0.16 : 0.08),
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: goingUp ? _jumpToTop : _jumpToSharh,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: colors.primary.withValues(alpha: goingUp ? 1.0 : (isDark ? 0.36 : 0.28)),
              width: 0.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                goingUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                size: 14,
                color: goingUp ? Colors.white : colors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                goingUp
                    ? ReadingStrings.backToHadith(isArabic)
                    : ReadingStrings.jumpToSharh(isArabic),
                style: AppStyles.xSmall.bold.copyWith(
                  color: goingUp ? Colors.white : colors.primary,
                  fontSize: 11,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSharhFlowSection(
    BuildContext context, {
    required SharhBookConfig config,
    required bool isDownloaded,
    required SharhDownloadStatus? downloadStatus,
  }) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final isArabic = context.isArabicLang;

    if (!isDownloaded) {
      return _buildEditorialDownloadCard(context, config, downloadStatus);
    }

    if (_isLoading && _result == null) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: colors.background.withValues(alpha: 0.6),
          border: Border(
            top: BorderSide(color: colors.natural.withValues(alpha: 0.16), width: 0.8),
          ),
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    final data = _result;
    if (data == null || !data.hasSharhText) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: colors.background.withValues(alpha: 0.6),
          border: Border(
            top: BorderSide(color: colors.natural.withValues(alpha: 0.16), width: 0.8),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 15, color: colors.natural),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                ReadingStrings.noSharhForHadith(isArabic),
                style: AppStyles.xSmall.copyWith(color: colors.natural),
              ),
            ),
          ],
        ),
      );
    }

    final sharhText = data.sharhText!.trim();
    final fullCopyText = '${data.source} (#${widget.hadith.id})\n\n$sharhText';
    final neutral = colors.onBackground.withValues(alpha: 0.68);

    return Container(
      decoration: BoxDecoration(
        color: colors.background.withValues(alpha: isDark ? 0.65 : 0.72),
        border: Border(
          top: BorderSide(color: colors.primary.withValues(alpha: isDark ? 0.35 : 0.24), width: 1.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Editorial Sharh Title Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 6, 8),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: colors.natural.withValues(alpha: isDark ? 0.24 : 0.16),
                      width: 0.7,
                    ),
                  ),
                  child: Icon(Icons.auto_stories_outlined, size: 18, color: colors.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? config.sharhTitleAr : config.sharhTitleEn,
                        style: AppStyles.small.bold.copyWith(color: colors.primary, height: 1.25),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        isArabic ? config.authorAr : config.authorEn,
                        style: AppStyles.xSmall.copyWith(color: colors.natural, fontSize: 11, height: 1.25),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: ReadingStrings.copySharhTooltip(isArabic),
                  icon: Icon(Icons.content_copy_rounded, size: 18, color: neutral),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    ClipboardHelper.copyText(fullCopyText);
                  },
                ),
                IconButton(
                  tooltip: ReadingStrings.shareSharhTooltip(isArabic),
                  icon: Icon(Icons.share_outlined, size: 18, color: neutral),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                  onPressed: () => ShareHelper.shareText(context, fullCopyText),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            indent: 12,
            endIndent: 12,
            thickness: 0.7,
            color: colors.natural.withValues(alpha: 0.16),
          ),
          // Sharh Commentary Text
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: BlocBuilder<ChangeHadithFontStyleCubit, ChangeHadithFontStyleState>(
              builder: (context, _) {
                return BlocBuilder<ChangeFontSizeSliderCubit, ChangeFontSizeSliderState>(
                  builder: (context, _) {
                    return SelectionArea(
                      child: Text(
                        sharhText,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.justify,
                        style: AppStyles.hadithContentFontStyle.copyWith(
                          color: colors.onBackground,
                          height: 1.9,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Effortless return to Hadith top at the end of commentary
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 14),
            child: Align(
              alignment: AlignmentDirectional.center,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: colors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                ),
                onPressed: _jumpToTop,
                icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                label: Text(
                  ReadingStrings.backToTopOfHadith(isArabic),
                  style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditorialDownloadCard(
    BuildContext context,
    SharhBookConfig config,
    SharhDownloadStatus? downloadStatus,
  ) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final isArabic = context.isArabicLang;
    final isDownloading = downloadStatus != null;
    final sizeMb = config.approxSizeMb.toStringAsFixed(1);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.natural.withValues(alpha: isDark ? 0.24 : 0.16),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
                    width: 0.7,
                  ),
                ),
                child: Icon(Icons.auto_stories_outlined, size: 19, color: colors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? config.sharhTitleAr : config.sharhTitleEn,
                      style: AppStyles.small.bold.copyWith(color: colors.onBackground, height: 1.25),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ReadingStrings.downloadSharhPrompt(sizeMb, isArabic),
                      style: AppStyles.xSmall.copyWith(color: colors.natural, fontSize: 11, height: 1.3),
                    ),
                  ],
                ),
              ),
              if (!isDownloading) ...[
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final ok = await context.read<SharhCubit>().downloadSharh(config);
                    if (!ok && context.mounted) {
                      ToatsHelper.error(ReadingStrings.downloadFailedMsg(isArabic));
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: const Size(44, 38),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    ReadingStrings.downloadSharhBtn(isArabic),
                    style: AppStyles.xSmall.bold.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ],
          ),
          if (isDownloading) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: downloadStatus.isIndexing ? null : downloadStatus.progress,
                minHeight: 5,
                backgroundColor: colors.natural.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  downloadStatus.isIndexing
                      ? ReadingStrings.indexingSharh(isArabic)
                      : ReadingStrings.downloadingSharh((downloadStatus.progress * 100).round(), isArabic),
                  style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => context.read<SharhCubit>().cancelDownload(config.bookId),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      ReadingStrings.cancelLabel(isArabic),
                      style: AppStyles.xSmall.bold.copyWith(color: colors.error),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
