import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../cubit/favorite_folders_cubit.dart';
import 'favorite_folder_chips_bar.dart';

class AssignFolderBottomSheet extends StatelessWidget {
  const AssignFolderBottomSheet({
    super.key,
    required this.bookId,
    required this.hadithId,
  });

  final int bookId;
  final int hadithId;

  static Future<void> show(
    BuildContext context, {
    required int bookId,
    required int hadithId,
  }) async {
    await context.read<FavoriteFoldersCubit>().loadFolders();
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.themeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => AssignFolderBottomSheet(bookId: bookId, hadithId: hadithId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    return SafeArea(
      child: BlocBuilder<FavoriteFoldersCubit, FavoriteFoldersState>(
        builder: (context, state) {
          final cubit = context.read<FavoriteFoldersCubit>();
          final currentFolderId = state.folderIdFor(bookId, hadithId);

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: colors.natural.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
                  child: Row(
                    children: [
                      Icon(Icons.folder_special_rounded, color: colors.primary),
                      const SizedBox(width: 8),
                      Text(
                        FavoritesNotesStrings.moveToFolderTitle(isArabic),
                        style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () async {
                          final newId = await FavoriteFolderChipsBar.showCreateFolderDialog(context);
                          if (newId != null && context.mounted) {
                            await cubit.assignHadithToFolder(bookId, hadithId, newId);
                            if (context.mounted) Navigator.of(context).pop();
                          }
                        },
                        icon: Icon(Icons.add, size: 18, color: colors.primary),
                        label: Text(
                          FavoritesNotesStrings.newFolder(isArabic),
                          style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 16),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: state.folders.length,
                    itemBuilder: (ctx, i) {
                      final folder = state.folders[i];
                      final isSelected = folder.id == currentFolderId;
                      final displayName = folder.isDefault
                          ? FavoritesNotesStrings.defaultFolderName(isArabic)
                          : folder.name;
                      return ListTile(
                        leading: Icon(
                          isSelected ? Icons.folder_rounded : Icons.folder_outlined,
                          color: isSelected ? colors.primary : colors.natural,
                        ),
                        title: Text(
                          displayName,
                          style: AppStyles.small.bold.copyWith(
                            color: isSelected ? colors.primary : colors.onBackground,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check_circle_rounded, color: colors.primary)
                            : Text(
                                '${folder.count}',
                                style: AppStyles.xSmall.copyWith(color: colors.natural),
                              ),
                        onTap: () async {
                          await cubit.assignHadithToFolder(bookId, hadithId, folder.id);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                            ToatsHelper.success(
                              FavoritesNotesStrings.movedToFolderToast(displayName, isArabic),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
