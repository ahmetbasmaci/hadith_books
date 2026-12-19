import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/local/l10n.dart';
import '../../../../core/core.dart';
import '../../../../src/app_router.dart';
import '../../../features.dart';

/// Displays the hadith commentary (Sharh) directly inline below the hadith text
/// so the user can read the hadith and immediately continue into its explanation
/// with zero extra taps.
class InlineHadithSharhSection extends StatefulWidget {
  const InlineHadithSharhSection({
    super.key,
    required this.bookId,
    required this.hadithId,
    required this.isFullPage,
  });

  final int bookId;
  final int hadithId;
  final bool isFullPage;

  @override
  State<InlineHadithSharhSection> createState() => _InlineHadithSharhSectionState();
}

class _InlineHadithSharhSectionState extends State<InlineHadithSharhSection> {
  HadithSharhResult? _result;
  bool _isLoading = false;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadSharh();
  }

  @override
  void didUpdateWidget(covariant InlineHadithSharhSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bookId != widget.bookId || oldWidget.hadithId != widget.hadithId) {
      _isExpanded = false;
      _loadSharh();
    }
  }

  Future<void> _loadSharh() async {
    if (!SharhConfig.hasSharhForBook(widget.bookId)) return;

    final cubit = context.read<SharhCubit>();
    final cached = cubit.getCachedHadithSharh(widget.bookId, widget.hadithId);
    if (cached != null) {
      if (mounted) {
        setState(() {
          _result = cached;
          _isLoading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() => _isLoading = true);
    }

    final fetched = await cubit.getHadithSharh(widget.bookId, widget.hadithId);
    if (!mounted) return;
    setState(() {
      _result = fetched;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = SharhConfig.byBookId(widget.bookId);
    if (config == null) return const SizedBox.shrink();

    return BlocConsumer<SharhCubit, SharhState>(
      listenWhen: (prev, curr) =>
          prev.isDownloaded(widget.bookId) != curr.isDownloaded(widget.bookId),
      listener: (context, state) {
        _loadSharh();
      },
      buildWhen: (prev, curr) =>
          prev.isDownloaded(widget.bookId) != curr.isDownloaded(widget.bookId) ||
          prev.downloadStatus(widget.bookId) != curr.downloadStatus(widget.bookId),
      builder: (context, sharhState) {
        final isDownloaded = sharhState.isDownloaded(widget.bookId);
        final downloadStatus = sharhState.downloadStatus(widget.bookId);

        if (!isDownloaded) {
          return _buildCompactDownloadCard(context, config, downloadStatus);
        }

        if (_isLoading && _result == null) {
          return Padding(
            padding: EdgeInsets.only(top: AppSizes.largeSpace),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        final data = _result;
        if (data == null || !data.hasSharhText) {
          return const SizedBox.shrink();
        }

        return _buildInlineSharhBody(context, config, data);
      },
    );
  }

  Widget _buildInlineSharhBody(
    BuildContext context,
    SharhBookConfig config,
    HadithSharhResult data,
  ) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final isArabic = context.isArabicLang;
    final text = data.sharhText!.trim();
    final isLongInList = !widget.isFullPage && text.length > 260;
    final showFullText = widget.isFullPage || _isExpanded || !isLongInList;
    final displayedText = showFullText ? text : '${text.substring(0, 260).trimRight()}...';
    final fullCopyText = '${data.source} (#${widget.hadithId})\n\n$text';

    return Container(
      margin: EdgeInsets.only(top: AppSizes.largeSpace),
      padding: EdgeInsets.all(AppSizes.screenPadding),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: isDark ? 0.08 : 0.05),
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
        border: Border.all(
          color: colors.primary.withValues(alpha: isDark ? 0.28 : 0.2),
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header bar: Sharh title + quick copy/share
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: isDark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.auto_stories_rounded, size: 17, color: colors.primary),
              ),
              HorizontalSpace.small(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? config.sharhTitleAr : config.sharhTitleEn,
                      style: AppStyles.small.bold.copyWith(color: colors.primary, height: 1.3),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      isArabic ? config.authorAr : config.authorEn,
                      style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.25),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isArabic ? 'نسخ الشرح' : 'Copy Sharh',
                icon: Icon(Icons.copy_rounded, size: 18, color: colors.copyBtn),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                onPressed: () => ClipboardHelper.copyText(fullCopyText),
              ),
              IconButton(
                tooltip: isArabic ? 'مشاركة الشرح' : 'Share Sharh',
                icon: Icon(Icons.share_rounded, size: 18, color: colors.shareBtn),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                onPressed: () => Share.share(fullCopyText),
              ),
            ],
          ),
          Divider(
            height: AppSizes.largeSpace,
            thickness: 0.7,
            color: colors.primary.withValues(alpha: 0.18),
          ),
          BlocBuilder<ChangeHadithFontStyleCubit, ChangeHadithFontStyleState>(
            builder: (context, _) {
              return BlocBuilder<ChangeFontSizeSliderCubit, ChangeFontSizeSliderState>(
                builder: (context, _) {
                  final style = AppStyles.hadithContentFontStyle.copyWith(
                    color: colors.onBackground,
                    height: 1.9,
                  );
                  return widget.isFullPage
                      ? SelectableText(
                          displayedText,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.justify,
                          style: style,
                        )
                      : Text(
                          displayedText,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.justify,
                          style: style,
                        );
                },
              );
            },
          ),
          if (isLongInList) ...[
            SizedBox(height: AppSizes.smallSpace),
            InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _isExpanded ? AppStrings.of(context).readLess : AppStrings.of(context).readMore,
                      style: AppStyles.small.bold.copyWith(
                        color: _isExpanded ? colors.error : colors.primary,
                      ),
                    ),
                    SizedBox(width: AppSizes.xsmallSpace),
                    Icon(
                      _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: _isExpanded ? colors.error : colors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompactDownloadCard(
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
      margin: EdgeInsets.only(top: AppSizes.largeSpace),
      padding: EdgeInsets.all(AppSizes.mediumSpace + 2),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
        border: Border.all(
          color: colors.natural.withValues(alpha: isDark ? 0.25 : 0.18),
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories_outlined, size: 20, color: colors.secondary),
              HorizontalSpace.small(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? config.sharhTitleAr : config.sharhTitleEn,
                      style: AppStyles.small.bold.copyWith(color: colors.onBackground, height: 1.3),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      isArabic
                          ? 'حمّل الشرح مرة واحدة ليظهر هنا تلقائياً ($sizeMb MB)'
                          : 'Download once to read inline here ($sizeMb MB)',
                      style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.3),
                    ),
                  ],
                ),
              ),
              if (!isDownloading) ...[
                HorizontalSpace.small(),
                ElevatedButton.icon(
                  onPressed: () async {
                    final ok = await context.read<SharhCubit>().downloadSharh(config);
                    if (!ok && context.mounted) {
                      ToatsHelper.error(
                        isArabic
                            ? 'تعذّر التحميل، تأكد من الاتصال بالإنترنت'
                            : 'Download failed. Check your connection.',
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.mediumSpace,
                      vertical: AppSizes.smallSpace,
                    ),
                    minimumSize: const Size(44, 38),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 17),
                  label: Text(
                    isArabic ? 'تحميل' : 'Download',
                    style: AppStyles.xSmall.bold,
                  ),
                ),
              ],
            ],
          ),
          if (isDownloading) ...[
            SizedBox(height: AppSizes.smallSpace + 2),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: downloadStatus.isIndexing ? null : downloadStatus.progress,
                minHeight: 6,
                backgroundColor: colors.natural.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
              ),
            ),
            SizedBox(height: AppSizes.xsmallSpace),
            Row(
              children: [
                Text(
                  downloadStatus.isIndexing
                      ? (isArabic ? 'جاري فهرسة الشرح وحفظه...' : 'Indexing commentary...')
                      : (isArabic
                          ? 'جاري التحميل... ${(downloadStatus.progress * 100).round()}%'
                          : 'Downloading... ${(downloadStatus.progress * 100).round()}%'),
                  style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => NavigatorHelper.pushNamed(AppRoutes.sharhManagerPage),
                  child: Text(
                    isArabic ? 'إدارة الشروح' : 'Manage',
                    style: AppStyles.xSmall.bold.copyWith(color: colors.secondary),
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
