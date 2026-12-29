import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';

import '../../../features.dart';

class FavoriteBody extends StatelessWidget {
  const FavoriteBody({super.key, required this.hadithBookEntities});

  final List<HadithBookEntity> hadithBookEntities;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HadithNotesCubit, HadithNotesState>(
      builder: (context, notesState) {
        return BlocBuilder<FavoriteFoldersCubit, FavoriteFoldersState>(
          builder: (context, foldersState) {
            return Column(
              children: [
                const SizedBox(height: 8),
                FavoriteFolderChipsBar(notesCount: notesState.count),
                const SizedBox(height: 8),
                Expanded(
                  child: foldersState.selectedFolderId == FavoriteFoldersState.myNotesFilterId
                      ? _buildNotesList(context, notesState)
                      : _buildFavoritesList(context, foldersState),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildFavoritesList(BuildContext context, FavoriteFoldersState foldersState) {
    final isArabic = context.isArabicLang;
    final allHadiths = hadithBookEntities.expand((e) => e.hadiths).toList();
    final filterId = foldersState.selectedFolderId;

    final filtered = filterId == null
        ? allHadiths
        : allHadiths
            .where((h) => foldersState.folderIdFor(h.bookId, h.id) == filterId)
            .toList();

    if (filtered.isEmpty) {
      if (filterId != null) {
        final folder = foldersState.folderById(filterId);
        final folderName = (folder == null || folder.isDefault)
            ? FavoritesNotesStrings.defaultFolderName(isArabic)
            : folder.name;
        return _emptyState(
          context,
          icon: Icons.folder_open_rounded,
          title: FavoritesNotesStrings.emptyFolderTitle(folderName, isArabic),
          subtitle: FavoritesNotesStrings.emptyFolderSubtitle(isArabic),
        );
      }
      return _emptyState(
        context,
        icon: Icons.favorite_border_rounded,
        title: FavoritesNotesStrings.emptyFavoritesTitle(isArabic),
        subtitle: FavoritesNotesStrings.emptyFavoritesSubtitle(isArabic),
      );
    }

    return AppScrollbar(
      controller: context.read<SettingsCubit>().scrollController,
      child: ListView.builder(
        controller: context.read<SettingsCubit>().scrollController,
        key: context.read<FavoriteCubit>().listKey,
        itemCount: filtered.length,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 6, bottom: 20),
        itemBuilder: (context, i) {
          final hadith = filtered[i];
          final bookEntity = hadithBookEntities.firstWhere((e) => e.id == hadith.bookId);
          return HadithCardItem(
            index: i,
            hadith: hadith,
            hadithBookEntity: bookEntity,
            showBookTitle: true,
            showFolderAction: true,
            afterFavoritePressed: (isFavorite) {
              context.read<FavoriteCubit>().removeItemFromList(hadith);
              context.read<FavoriteFoldersCubit>().loadFolders();
            },
            isPageView: false,
          );
        },
      ),
    );
  }

  Widget _buildNotesList(BuildContext context, HadithNotesState notesState) {
    final isArabic = context.isArabicLang;
    final notesList = notesState.notes.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    if (notesList.isEmpty) {
      return _emptyState(
        context,
        icon: Icons.edit_note_rounded,
        title: FavoritesNotesStrings.emptyNotesTitle(isArabic),
        subtitle: FavoritesNotesStrings.emptyNotesSubtitle(isArabic),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      itemCount: notesList.length,
      itemBuilder: (context, i) {
        final note = notesList[i];
        final bookEnum = HadithBooksEnum.values.firstWhere(
          (e) => e.bookId == note.bookId,
          orElse: () => HadithBooksEnum.bukhari,
        );
        return FutureBuilder<HadithBookEntity>(
          future: context.read<HadithHomeCubit>().getHadithBook(bookEnum),
          builder: (ctx, snap) {
            if (!snap.hasData) return const SizedBox.shrink();
            final book = snap.data!;
            final idx = book.hadiths.indexWhere((h) => h.id == note.hadithId);
            if (idx == -1) return const SizedBox.shrink();
            return HadithCardItem(
              index: i,
              hadith: book.hadiths[idx],
              hadithBookEntity: book,
              showBookTitle: true,
              isPageView: false,
            );
          },
        );
      },
    );
  }

  Widget _emptyState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final colors = context.themeColors;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      children: [
        SizedBox(height: context.height * 0.16),
        Icon(icon, size: 64, color: colors.natural.withValues(alpha: 0.45)),
        VerticalSpace.medium(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.largeSpace),
          child: Text(
            title,
            style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
            textAlign: TextAlign.center,
          ),
        ),
        VerticalSpace.small(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.xLargeSpace),
          child: Text(
            subtitle,
            style: AppStyles.small.copyWith(color: colors.natural, height: 1.6),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
