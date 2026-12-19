import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/core.dart';
import '../../../../src/app_router.dart';
import '../../../features.dart';

class SharhBottomSheet extends StatefulWidget {
  const SharhBottomSheet({
    super.key,
    required this.bookId,
    required this.hadithId,
  });

  final int bookId;
  final int hadithId;

  static Future<void> show(BuildContext context, {required int bookId, required int hadithId}) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<SharhCubit>(),
        child: SharhBottomSheet(bookId: bookId, hadithId: hadithId),
      ),
    );
  }

  @override
  State<SharhBottomSheet> createState() => _SharhBottomSheetState();
}

class _SharhBottomSheetState extends State<SharhBottomSheet> {
  Future<HadithSharhResult?>? _sharhFuture;

  @override
  void initState() {
    super.initState();
    _loadSharh();
  }

  void _loadSharh() {
    _sharhFuture = context.read<SharhCubit>().getHadithSharh(widget.bookId, widget.hadithId);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    final config = SharhConfig.byBookId(widget.bookId);

    if (config == null) {
      return const SizedBox.shrink();
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.borderRadius + 4)),
          ),
          child: BlocConsumer<SharhCubit, SharhState>(
            listenWhen: (prev, curr) =>
                !prev.isDownloaded(widget.bookId) && curr.isDownloaded(widget.bookId),
            listener: (context, state) {
              setState(() {
                _loadSharh();
              });
            },
            builder: (context, sharhState) {
              return Column(
                children: [
                  SizedBox(height: AppSizes.smallSpace + 2),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.natural.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.mediumSpace,
                      AppSizes.smallSpace,
                      AppSizes.smallSpace,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: context.isDark ? 0.2 : 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.auto_stories_rounded, size: 20, color: colors.primary),
                        ),
                        HorizontalSpace.small(),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic ? config.sharhTitleAr : config.sharhTitleEn,
                                style: AppStyles.normal.bold.copyWith(color: colors.onBackground, height: 1.3),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${isArabic ? config.authorAr : config.authorEn}  •  #${widget.hadithId}',
                                style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.3),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: isArabic ? 'إدارة الشروح' : 'Manage Commentaries',
                          icon: Icon(Icons.library_books_outlined, color: colors.secondary),
                          onPressed: () {
                            Navigator.of(context).pop();
                            NavigatorHelper.pushNamed(AppRoutes.sharhManagerPage);
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.close_rounded, color: colors.natural),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, thickness: 0.7, color: colors.natural.withValues(alpha: 0.2)),
                  Expanded(
                    child: FutureBuilder<HadithSharhResult?>(
                      future: _sharhFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final data = snapshot.data;
                        if (data == null || !data.isPackageDownloaded) {
                          return _buildDownloadPrompt(context, config, sharhState, scrollController);
                        }
                        if (!data.hasSharhText) {
                          return _buildNoEntryState(context, config, scrollController);
                        }
                        return _buildSharhContent(context, data, scrollController);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDownloadPrompt(
    BuildContext context,
    SharhBookConfig config,
    SharhState state,
    ScrollController controller,
  ) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    final downloadStatus = state.downloadStatus(config.bookId);
    final isDownloading = downloadStatus != null;

    return SingleChildScrollView(
      controller: controller,
      padding: EdgeInsets.all(AppSizes.largeSpace + 4),
      child: Column(
        children: [
          VerticalSpace.medium(),
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: context.isDark ? 0.18 : 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.cloud_download_outlined, size: 34, color: colors.primary),
          ),
          VerticalSpace.medium(),
          Text(
            isArabic ? 'كتاب الشرح غير محمّل بعد' : 'Commentary Not Downloaded Yet',
            style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSizes.smallSpace),
          Text(
            isArabic
                ? 'حمّل "${config.sharhTitleAr}" (${config.approxSizeMb.toStringAsFixed(1)} MB) مرة واحدة لقراءة شرح جميع أحاديث الكتاب بدون إنترنت.'
                : 'Download "${config.sharhTitleEn}" (${config.approxSizeMb.toStringAsFixed(1)} MB) once to read offline commentaries for this book.',
            style: AppStyles.small.copyWith(color: colors.natural, height: 1.7),
            textAlign: TextAlign.center,
          ),
          VerticalSpace.large(),
          if (isDownloading) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: downloadStatus.isIndexing ? null : downloadStatus.progress,
                minHeight: 7,
                backgroundColor: colors.natural.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
              ),
            ),
            VerticalSpace.small(),
            Text(
              downloadStatus.isIndexing
                  ? (isArabic ? 'جاري فهرسة الشرح وحفظه محلياً...' : 'Indexing commentary locally...')
                  : (isArabic
                      ? 'جاري التحميل... ${(downloadStatus.progress * 100).round()}%'
                      : 'Downloading... ${(downloadStatus.progress * 100).round()}%'),
              style: AppStyles.small.bold.copyWith(color: colors.primary),
            ),
          ] else ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final ok = await context.read<SharhCubit>().downloadSharh(config);
                  if (!ok && context.mounted) {
                    ToatsHelper.error(
                      isArabic
                          ? 'تعذّر التحميل، تأكد من الاتصال بالإنترنت'
                          : 'Download failed. Please check your connection.',
                    );
                  }
                },
                icon: const Icon(Icons.download_rounded, size: 20),
                label: Text(
                  isArabic
                      ? 'تحميل الشرح الآن (${config.approxSizeMb.toStringAsFixed(1)} MB)'
                      : 'Download Now (${config.approxSizeMb.toStringAsFixed(1)} MB)',
                  style: AppStyles.normal.bold,
                ),
              ),
            ),
            VerticalSpace.small(),
            TextButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                NavigatorHelper.pushNamed(AppRoutes.sharhManagerPage);
              },
              icon: const Icon(Icons.library_books_outlined, size: 18),
              label: Text(
                isArabic ? 'استعراض جميع كتب الشروح' : 'Browse All Commentary Books',
                style: AppStyles.small.bold.copyWith(color: colors.secondary),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoEntryState(BuildContext context, SharhBookConfig config, ScrollController controller) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    return SingleChildScrollView(
      controller: controller,
      padding: EdgeInsets.all(AppSizes.largeSpace + 4),
      child: Column(
        children: [
          VerticalSpace.large(),
          Icon(Icons.info_outline_rounded, size: 42, color: colors.natural),
          VerticalSpace.medium(),
          Text(
            isArabic
                ? 'لم يرد شرح منفصل لهذا الحديث برقم #${widget.hadithId} في ${config.sharhTitleAr}'
                : 'No separate commentary entry was found for hadith #${widget.hadithId} in ${config.sharhTitleEn}',
            style: AppStyles.normal.copyWith(color: colors.natural, height: 1.6),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSharhContent(
    BuildContext context,
    HadithSharhResult data,
    ScrollController controller,
  ) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    final fullCopyText = '${data.source} (#${widget.hadithId})\n\n${data.sharhText ?? ''}';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            controller: controller,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(AppSizes.screenPadding + 4),
            child: BlocBuilder<ChangeHadithFontStyleCubit, ChangeHadithFontStyleState>(
              builder: (context, _) {
                return BlocBuilder<ChangeFontSizeSliderCubit, ChangeFontSizeSliderState>(
                  builder: (context, _) {
                    return SelectableText(
                      data.sharhText ?? '',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.justify,
                      style: AppStyles.hadithContentFontStyle.copyWith(
                        color: colors.onBackground,
                        height: 1.9,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.screenPadding,
            vertical: AppSizes.smallSpace,
          ),
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(top: BorderSide(color: colors.natural.withValues(alpha: 0.16), width: 0.7)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ClipboardHelper.copyText(fullCopyText);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.copyBtn,
                    side: BorderSide(color: colors.copyBtn.withValues(alpha: 0.4)),
                    minimumSize: const Size(44, 42),
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(isArabic ? 'نسخ الشرح' : 'Copy Sharh', style: AppStyles.small.bold),
                ),
              ),
              HorizontalSpace.small(),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Share.share(fullCopyText),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.shareBtn,
                    side: BorderSide(color: colors.shareBtn.withValues(alpha: 0.4)),
                    minimumSize: const Size(44, 42),
                  ),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: Text(isArabic ? 'مشاركة' : 'Share', style: AppStyles.small.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
