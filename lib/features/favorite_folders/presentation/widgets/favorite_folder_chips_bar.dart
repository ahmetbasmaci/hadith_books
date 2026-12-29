import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../domain/entities/favorite_folder_entity.dart';
import '../cubit/favorite_folders_cubit.dart';

class FavoriteFolderChipsBar extends StatelessWidget {
  const FavoriteFolderChipsBar({super.key, required this.notesCount});

  final int notesCount;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return BlocBuilder<FavoriteFoldersCubit, FavoriteFoldersState>(
      builder: (context, state) {
        final cubit = context.read<FavoriteFoldersCubit>();
        return SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
            children: [
              _chip(
                context: context,
                label: FavoritesNotesStrings.allTab(isArabic),
                icon: Icons.favorite_rounded,
                selected: state.selectedFolderId == null,
                accent: colors.primary,
                onTap: () => cubit.selectFilter(null),
              ),
              const SizedBox(width: 8),
              _chip(
                context: context,
                label: notesCount > 0
                    ? '${FavoritesNotesStrings.myNotesTab(isArabic)} ($notesCount)'
                    : FavoritesNotesStrings.myNotesTab(isArabic),
                icon: Icons.edit_note_rounded,
                selected: state.selectedFolderId == FavoriteFoldersState.myNotesFilterId,
                accent: colors.secondary,
                onTap: () => cubit.selectFilter(FavoriteFoldersState.myNotesFilterId),
              ),
              for (final folder in state.folders) ...[
                const SizedBox(width: 8),
                _chip(
                  context: context,
                  label: folder.count > 0
                      ? '${_folderLabel(folder, isArabic)} (${folder.count})'
                      : _folderLabel(folder, isArabic),
                  icon: Icons.folder_rounded,
                  selected: state.selectedFolderId == folder.id,
                  accent: colors.primary,
                  onTap: () => cubit.selectFilter(folder.id),
                  onLongPress: folder.isDefault
                      ? null
                      : () => _showFolderOptionsDialog(context, folder),
                ),
              ],
              const SizedBox(width: 8),
              ActionChip(
                avatar: Icon(Icons.create_new_folder_outlined, size: 17, color: colors.primary),
                label: Text(
                  FavoritesNotesStrings.newFolder(isArabic),
                  style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                ),
                backgroundColor: colors.primary.withValues(alpha: isDark ? 0.16 : 0.08),
                side: BorderSide(color: colors.primary.withValues(alpha: 0.35)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                onPressed: () => showCreateFolderDialog(context),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _folderLabel(FavoriteFolderEntity folder, bool isArabic) {
    if (folder.isDefault) return FavoritesNotesStrings.defaultFolderName(isArabic);
    return folder.name;
  }

  Widget _chip({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool selected,
    required Color accent,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    final colors = context.themeColors;
    final isDark = context.isDark;
    return GestureDetector(
      onLongPress: onLongPress,
      child: ChoiceChip(
        avatar: Icon(icon, size: 16, color: selected ? accent : colors.natural),
        label: Text(
          label,
          style: AppStyles.xSmall.bold.copyWith(
            color: selected ? accent : colors.onBackground,
            height: 1.2,
          ),
        ),
        selected: selected,
        showCheckmark: false,
        selectedColor: accent.withValues(alpha: isDark ? 0.25 : 0.14),
        backgroundColor: colors.surface,
        side: BorderSide(
          color: selected ? accent : colors.natural.withValues(alpha: 0.22),
          width: selected ? 1.1 : 0.8,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        onSelected: (_) => onTap(),
      ),
    );
  }

  static Future<int?> showCreateFolderDialog(BuildContext context) async {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final controller = TextEditingController();
    final cubit = context.read<FavoriteFoldersCubit>();

    final createdName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.borderRadius)),
        title: Text(
          FavoritesNotesStrings.newFolder(isArabic),
          style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              style: AppStyles.normal.copyWith(color: colors.onBackground),
              decoration: InputDecoration(
                hintText: FavoritesNotesStrings.folderNameHint(isArabic),
                filled: true,
                fillColor: colors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              FavoritesNotesStrings.folderSuggestionsLabel(isArabic),
              style: AppStyles.xSmall.bold.copyWith(color: colors.natural),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final suggestion in FavoritesNotesStrings.starterFolders(isArabic))
                  ActionChip(
                    label: Text(suggestion, style: AppStyles.xSmall.copyWith(color: colors.primary)),
                    backgroundColor: colors.primary.withValues(alpha: 0.1),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                    onPressed: () => controller.text = suggestion,
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(FavoritesNotesStrings.cancel(isArabic)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(FavoritesNotesStrings.save(isArabic)),
          ),
        ],
      ),
    );
    controller.dispose();

    if (createdName != null && createdName.isNotEmpty) {
      final id = await cubit.createFolder(createdName);
      ToatsHelper.success(FavoritesNotesStrings.folderCreatedToast(isArabic));
      return id;
    }
    return null;
  }

  static Future<void> _showFolderOptionsDialog(
    BuildContext context,
    FavoriteFolderEntity folder,
  ) async {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final cubit = context.read<FavoriteFoldersCubit>();

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.edit_outlined, color: colors.secondary),
              title: Text(
                FavoritesNotesStrings.renameFolder(isArabic),
                style: AppStyles.small.bold.copyWith(color: colors.onBackground),
              ),
              onTap: () => Navigator.of(ctx).pop('rename'),
            ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: colors.error),
              title: Text(
                FavoritesNotesStrings.deleteFolder(isArabic),
                style: AppStyles.small.bold.copyWith(color: colors.error),
              ),
              onTap: () => Navigator.of(ctx).pop('delete'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted || action == null) return;

    if (action == 'rename') {
      final controller = TextEditingController(text: folder.name);
      final newName = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: colors.surface,
          title: Text(
            FavoritesNotesStrings.renameFolder(isArabic),
            style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: AppStyles.normal.copyWith(color: colors.onBackground),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(FavoritesNotesStrings.cancel(isArabic)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
              child: Text(FavoritesNotesStrings.save(isArabic)),
            ),
          ],
        ),
      );
      controller.dispose();
      if (newName != null && newName.isNotEmpty) {
        await cubit.renameFolder(folder.id, newName);
      }
    } else if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: colors.surface,
          title: Text(
            FavoritesNotesStrings.deleteFolder(isArabic),
            style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
          ),
          content: Text(
            FavoritesNotesStrings.deleteFolderConfirm(folder.name, isArabic),
            style: AppStyles.small.copyWith(color: colors.natural, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(FavoritesNotesStrings.cancel(isArabic)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: colors.error),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(FavoritesNotesStrings.delete(isArabic)),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        await cubit.deleteFolder(folder.id);
        ToatsHelper.success(FavoritesNotesStrings.folderDeletedToast(isArabic));
      }
    }
  }
}
