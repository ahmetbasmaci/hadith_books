import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/local/l10n.dart';
import '../../../../core/core.dart';
import '../../../features.dart';

class SharhManagerPage extends StatefulWidget {
  const SharhManagerPage({super.key});

  @override
  State<SharhManagerPage> createState() => _SharhManagerPageState();
}

class _SharhManagerPageState extends State<SharhManagerPage> {
  @override
  void initState() {
    super.initState();
    context.read<SharhCubit>().loadDownloadedPackages();
  }

  Future<void> _confirmDeleteBook(BuildContext context, SharhBookConfig config) async {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final title = isArabic ? config.sharhTitleAr : config.sharhTitleEn;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.borderRadius)),
        title: Text(
          SharhStrings.deleteTitle(isArabic),
          style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
        ),
        content: Text(
          SharhStrings.deleteMessage(title, isArabic),
          style: AppStyles.small.copyWith(color: colors.natural, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppStrings.of(context).close),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(SharhStrings.deleteBtn(isArabic)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final ok = await context.read<SharhCubit>().deleteSharh(config.bookId);
      if (ok && context.mounted) {
        ToatsHelper.success(SharhStrings.deletedToast(isArabic));
      }
    }
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.borderRadius)),
        title: Text(
          SharhStrings.deleteAllTitle(isArabic),
          style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
        ),
        content: Text(
          SharhStrings.deleteAllMessage(isArabic),
          style: AppStyles.small.copyWith(color: colors.natural, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppStrings.of(context).close),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(SharhStrings.deleteAllBtn(isArabic)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final ok = await context.read<SharhCubit>().deleteAllSharhs();
      if (ok && context.mounted) {
        ToatsHelper.success(SharhStrings.deletedAllToast(isArabic));
      }
    }
  }

  Future<void> _downloadBook(BuildContext context, SharhBookConfig config) async {
    final isArabic = context.isArabicLang;
    final ok = await context.read<SharhCubit>().downloadSharh(config);
    if (!context.mounted) return;
    if (ok) {
      final title = isArabic ? config.sharhTitleAr : config.sharhTitleEn;
      ToatsHelper.success(SharhStrings.downloadedToast(title, isArabic));
    } else {
      ToatsHelper.error(SharhStrings.downloadFailedToast(isArabic));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: BlocBuilder<SharhCubit, SharhState>(
          builder: (context, state) {
            return Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.xsmallSpace,
                    vertical: AppSizes.smallSpace,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border(
                      bottom: BorderSide(color: colors.natural.withValues(alpha: 0.16), width: 0.7),
                    ),
                  ),
                  child: Row(
                    children: [
                      const AppBackBtn(),
                      SizedBox(width: AppSizes.xsmallSpace),
                      Expanded(
                        child: Text(
                          SharhStrings.pageTitle(isArabic),
                          style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (state.downloadedCount > 0 && state.activeDownloads.isEmpty)
                        TextButton.icon(
                          onPressed: () => _confirmDeleteAll(context),
                          icon: Icon(Icons.delete_sweep_outlined, size: 18, color: colors.error),
                          label: Text(
                            SharhStrings.clearAll(isArabic),
                            style: AppStyles.xSmall.bold.copyWith(color: colors.error),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      AppSizes.mediumSpace,
                      AppSizes.screenPadding,
                      AppSizes.xLargeSpace,
                    ),
                    itemCount: SharhConfig.catalog.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _buildSummaryCard(context, state);
                      }
                      final config = SharhConfig.catalog[index - 1];
                      return _buildSharhBookCard(context, config, state);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, SharhState state) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final isArabic = context.isArabicLang;
    final totalBooks = SharhConfig.catalog.length;
    final usedMb = state.totalDownloadedMb.toStringAsFixed(1);

    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.largeSpace),
      padding: EdgeInsets.all(AppSizes.largeSpace),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
        border: Border.all(color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.natural.withValues(alpha: isDark ? 0.24 : 0.18),
                    width: 0.7,
                  ),
                ),
                child: Icon(Icons.auto_stories_outlined, color: colors.primary, size: 22),
              ),
              HorizontalSpace.medium(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      SharhStrings.bannerTitle(isArabic),
                      style: AppStyles.normal.bold.copyWith(color: colors.onBackground, height: 1.3),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      SharhStrings.bannerSubtitle(isArabic),
                      style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          VerticalSpace.medium(),
          Row(
            children: [
              _statPill(
                context,
                icon: Icons.download_done_rounded,
                label: SharhStrings.downloadedStat(isArabic),
                value: '${state.downloadedCount} / $totalBooks',
              ),
              HorizontalSpace.small(),
              _statPill(
                context,
                icon: Icons.storage_outlined,
                label: SharhStrings.storageStat(isArabic),
                value: '$usedMb MB',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statPill(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSizes.mediumSpace,
          vertical: AppSizes.smallSpace,
        ),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
          border: Border.all(
            color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
            width: 0.7,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: colors.primary),
            HorizontalSpace.small(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.2)),
                  Text(value, style: AppStyles.small.bold.copyWith(color: colors.primary, height: 1.3)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSharhBookCard(BuildContext context, SharhBookConfig config, SharhState state) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    final isArabic = context.isArabicLang;

    final downloadedPkg = state.downloadedPackages[config.bookId];
    final isDownloaded = downloadedPkg != null;
    final downloadStatus = state.downloadStatus(config.bookId);
    final isDownloading = downloadStatus != null;
    final isDeleting = state.isDeleting(config.bookId);

    final sharhTitle = isArabic ? config.sharhTitleAr : config.sharhTitleEn;
    final authorName = isArabic ? config.authorAr : config.authorEn;
    final sizeText = isDownloaded
        ? '${downloadedPkg.sizeMb.toStringAsFixed(1)} MB'
        : '${config.approxSizeMb.toStringAsFixed(1)} MB';

    return Container(
      margin: EdgeInsets.only(bottom: AppSizes.mediumSpace),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
        border: Border.all(
          color: isDownloaded
              ? colors.success.withValues(alpha: isDark ? 0.35 : 0.28)
              : colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
          width: isDownloaded ? 1.0 : 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                child: Image.asset(
                  config.bookEnum.bookImage,
                  width: 48,
                  height: 62,
                  fit: BoxFit.cover,
                ),
              ),
              HorizontalSpace.medium(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: AppSizes.smallSpace, vertical: 2),
                          decoration: BoxDecoration(
                            color: colors.background,
                            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                            border: Border.all(
                              color: colors.natural.withValues(alpha: isDark ? 0.22 : 0.16),
                              width: 0.7,
                            ),
                          ),
                          child: Text(
                            config.bookEnum.bookName,
                            style: AppStyles.xSmall.bold.copyWith(color: colors.primary, height: 1.3),
                          ),
                        ),
                        const Spacer(),
                        if (isDownloaded)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: AppSizes.smallSpace, vertical: 2),
                            decoration: BoxDecoration(
                              color: colors.success.withValues(alpha: isDark ? 0.2 : 0.12),
                              borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded, size: 13, color: colors.success),
                                const SizedBox(width: 4),
                                Text(
                                  SharhStrings.savedBadge(isArabic),
                                  style: AppStyles.xSmall.bold.copyWith(color: colors.success, height: 1.3),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: AppSizes.xsmallSpace + 2),
                    Text(
                      sharhTitle,
                      style: AppStyles.normal.bold.copyWith(color: colors.onBackground, height: 1.35),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      authorName,
                      style: AppStyles.small.copyWith(color: colors.natural, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isDownloading) ...[
            VerticalSpace.medium(),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: downloadStatus.isIndexing ? null : downloadStatus.progress,
                minHeight: 6,
                backgroundColor: colors.natural.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
              ),
            ),
            SizedBox(height: AppSizes.xsmallSpace + 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    downloadStatus.isIndexing
                        ? SharhStrings.indexingStatus(isArabic)
                        : SharhStrings.downloadingStatus((downloadStatus.progress * 100).round(), isArabic),
                    style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                  ),
                ),
                if (!downloadStatus.isIndexing)
                  TextButton.icon(
                    onPressed: () => context.read<SharhCubit>().cancelDownload(config.bookId),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.error,
                      visualDensity: VisualDensity.compact,
                      minimumSize: const Size(44, 32),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: Text(
                      SharhStrings.cancelBtn(isArabic),
                      style: AppStyles.xSmall.bold.copyWith(color: colors.error),
                    ),
                  ),
              ],
            ),
          ] else ...[
            VerticalSpace.medium(),
            Row(
              children: [
                Icon(Icons.sd_storage_outlined, size: 15, color: colors.natural),
                const SizedBox(width: 4),
                Text(
                  sizeText,
                  style: AppStyles.xSmall.copyWith(color: colors.natural),
                ),
                if (isDownloaded) ...[
                  Text('  •  ', style: AppStyles.xSmall.copyWith(color: colors.natural)),
                  Text(
                    SharhStrings.entriesCount(downloadedPkg.entriesCount, isArabic),
                    style: AppStyles.xSmall.copyWith(color: colors.natural),
                  ),
                ],
                const Spacer(),
                if (isDeleting)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else if (isDownloaded)
                  OutlinedButton.icon(
                    onPressed: () => _confirmDeleteBook(context, config),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.error.withValues(alpha: 0.5)),
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSizes.mediumSpace,
                        vertical: AppSizes.smallSpace,
                      ),
                      minimumSize: const Size(44, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(SharhStrings.deleteBtn(isArabic), style: AppStyles.xSmall.bold),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: () => _downloadBook(context, config),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSizes.mediumSpace + 2,
                        vertical: AppSizes.smallSpace,
                      ),
                      minimumSize: const Size(44, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius),
                      ),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 18, color: Colors.white),
                    label: Text(
                      SharhStrings.downloadBtn(isArabic),
                      style: AppStyles.xSmall.bold.copyWith(color: Colors.white),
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
