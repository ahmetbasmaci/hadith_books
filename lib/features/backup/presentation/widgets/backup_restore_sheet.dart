import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../../src/injection_manager.dart';
import '../../../features.dart';

class BackupRestoreSheet extends StatefulWidget {
  const BackupRestoreSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.themeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const BackupRestoreSheet(),
    );
  }

  @override
  State<BackupRestoreSheet> createState() => _BackupRestoreSheetState();
}

class _BackupRestoreSheetState extends State<BackupRestoreSheet> {
  final TextEditingController _jsonController = TextEditingController();
  bool _showImportField = false;
  bool _isBusy = false;
  BackupPreview? _preview;

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  Future<void> _exportJson(BuildContext buttonCtx) async {
    final isArabic = context.isArabicLang;
    setState(() => _isBusy = true);
    try {
      final file = await InjectionManager.instance.userDataBackupService.writeBackupTempFile();
      if (!mounted || !buttonCtx.mounted) return;
      await ShareHelper.shareFile(
        buttonCtx,
        file.path,
        mimeType: 'application/json',
        text: BackupStrings.sheetTitle(isArabic),
      );
    } catch (_) {
      if (mounted) ToatsHelper.error(BackupStrings.exportError(isArabic));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _exportNotesText(BuildContext buttonCtx) async {
    final isArabic = context.isArabicLang;
    setState(() => _isBusy = true);
    try {
      final doc = await InjectionManager.instance.userDataBackupService
          .buildStudyNotesDocument(isArabic: isArabic);
      if (!mounted || !buttonCtx.mounted) return;
      if (doc == null || doc.isEmpty) {
        ToatsHelper.info(BackupStrings.noNotesToExport(isArabic));
        return;
      }
      await ShareHelper.shareText(buttonCtx, doc);
    } catch (_) {
      if (mounted) ToatsHelper.error(BackupStrings.exportError(isArabic));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _previewImport() {
    final isArabic = context.isArabicLang;
    try {
      final preview = InjectionManager.instance.userDataBackupService
          .parseAndPreview(_jsonController.text);
      setState(() => _preview = preview);
    } catch (_) {
      setState(() => _preview = null);
      ToatsHelper.error(BackupStrings.invalidJsonError(isArabic));
    }
  }

  Future<void> _confirmImport() async {
    final preview = _preview;
    if (preview == null) return;
    final isArabic = context.isArabicLang;
    setState(() => _isBusy = true);
    try {
      await InjectionManager.instance.userDataBackupService.mergeBackup(preview);
      if (!mounted) return;
      await context.read<FavoriteFoldersCubit>().loadFolders();
      if (!mounted) return;
      await context.read<HadithNotesCubit>().loadNotes();
      if (!mounted) return;
      await context.read<FavoriteCubit>().updateSavedData();
      if (!mounted) return;
      ToatsHelper.success(BackupStrings.importSuccess(isArabic));
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) ToatsHelper.error(BackupStrings.invalidJsonError(isArabic));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.largeSpace,
        AppSizes.mediumSpace,
        AppSizes.largeSpace,
        MediaQuery.of(context).viewInsets.bottom + AppSizes.largeSpace,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.natural.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.cloud_sync_rounded, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    BackupStrings.sheetTitle(isArabic),
                    style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(
              BackupStrings.sheetSubtitle(isArabic),
              style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.5),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (btnCtx) => _actionTile(
                context,
                icon: Icons.upload_file_rounded,
                color: colors.primary,
                title: BackupStrings.exportJsonTitle(isArabic),
                subtitle: BackupStrings.exportJsonSubtitle(isArabic),
                onTap: _isBusy ? null : () => _exportJson(btnCtx),
              ),
            ),
            const SizedBox(height: 10),
            Builder(
              builder: (btnCtx) => _actionTile(
                context,
                icon: Icons.description_outlined,
                color: colors.secondary,
                title: BackupStrings.exportNotesTextTitle(isArabic),
                subtitle: BackupStrings.exportNotesTextSubtitle(isArabic),
                onTap: _isBusy ? null : () => _exportNotesText(btnCtx),
              ),
            ),
            const SizedBox(height: 10),
            _actionTile(
              context,
              icon: Icons.download_for_offline_outlined,
              color: colors.warning,
              title: BackupStrings.importJsonTitle(isArabic),
              subtitle: BackupStrings.importJsonSubtitle(isArabic),
              onTap: _isBusy ? null : () => setState(() => _showImportField = !_showImportField),
            ),
            if (_showImportField) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _jsonController,
                maxLines: 5,
                textDirection: TextDirection.ltr,
                style: AppStyles.xSmall.copyWith(color: colors.onBackground),
                decoration: InputDecoration(
                  hintText: BackupStrings.pasteHint(isArabic),
                  filled: true,
                  fillColor: colors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) {
                  if (_preview != null) setState(() => _preview = null);
                },
              ),
              const SizedBox(height: 10),
              if (_preview != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.success.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    BackupStrings.previewSummary(
                      _preview!.foldersCount,
                      _preview!.favoritesCount,
                      _preview!.notesCount,
                      isArabic,
                    ),
                    style: AppStyles.small.bold.copyWith(color: colors.success),
                    textAlign: TextAlign.center,
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isBusy ? null : _previewImport,
                      child: Text(BackupStrings.previewButton(isArabic)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_isBusy || _preview == null) ? null : _confirmImport,
                      child: Text(BackupStrings.confirmMergeButton(isArabic)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    return Material(
      color: colors.background,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.natural.withValues(alpha: 0.2), width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppStyles.small.bold.copyWith(color: colors.onBackground)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.4)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: colors.natural),
            ],
          ),
        ),
      ),
    );
  }
}
