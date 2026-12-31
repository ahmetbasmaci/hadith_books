import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';

import '../../../features.dart';

class FavoriteBody extends StatefulWidget {
  const FavoriteBody({super.key, required this.hadithBookEntities});

  final List<HadithBookEntity> hadithBookEntities;

  @override
  State<FavoriteBody> createState() => _FavoriteBodyState();
}

class _FavoriteBodyState extends State<FavoriteBody> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    return BlocBuilder<HadithNotesCubit, HadithNotesState>(
      builder: (context, notesState) {
        return BlocBuilder<FavoriteFoldersCubit, FavoriteFoldersState>(
          builder: (context, foldersState) {
            return Column(
              children: [
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FavoriteFolderChipsBar(notesCount: notesState.count),
                    ),
                    IconButton(
                      tooltip: BackupStrings.sheetTitle(isArabic),
                      onPressed: () => BackupRestoreSheet.show(context),
                      icon: Icon(Icons.cloud_sync_outlined, color: colors.secondary, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: foldersState.selectedFolderId == FavoriteFoldersState.myNotesFilterId
                      ? _BatchNotesList(notesState: notesState)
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
    final allHadiths = widget.hadithBookEntities.expand((e) => e.hadiths).toList();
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
      controller: _scrollController,
      child: ListView.builder(
        controller: _scrollController,
        key: context.read<FavoriteCubit>().listKey,
        itemCount: filtered.length,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 6, bottom: 20),
        itemBuilder: (context, i) {
          final hadith = filtered[i];
          final bookEntity = widget.hadithBookEntities.firstWhere((e) => e.id == hadith.bookId);
          return HadithCardItem(
            index: i,
            hadith: hadith,
            hadithBookEntity: bookEntity,
            showBookTitle: true,
            showFolderAction: true,
            afterFavoritePressed: (isFavorite) {
              context.read<FavoriteFoldersCubit>().loadFolders();
            },
            isPageView: false,
          );
        },
      ),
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

/// Loads all noted hadiths in ONE single SQLite batch query (fixes P4 flicker & per-card Futures).
class _BatchNotesList extends StatefulWidget {
  const _BatchNotesList({required this.notesState});

  final HadithNotesState notesState;

  @override
  State<_BatchNotesList> createState() => _BatchNotesListState();
}

class _BatchNotesListState extends State<_BatchNotesList> {
  Future<Map<String, ({HadithBookEntity bookShell, HadithEntity hadith})>>? _batchFuture;
  String _signature = '';

  void _ensureBatchLoaded() {
    final notesList = widget.notesState.notes.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final sig = notesList.map((n) => '${n.bookId}_${n.hadithId}').join(',');
    if (sig == _signature && _batchFuture != null) return;
    _signature = sig;
    final keys = [for (final n in notesList) (n.bookId, n.hadithId)];
    _batchFuture = context.read<HadithHomeCubit>().getHadithsByKeys(keys);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final notesList = widget.notesState.notes.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    if (notesList.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: [
          SizedBox(height: context.height * 0.16),
          Icon(Icons.edit_note_rounded, size: 64, color: colors.natural.withValues(alpha: 0.45)),
          VerticalSpace.medium(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.largeSpace),
            child: Text(
              FavoritesNotesStrings.emptyNotesTitle(isArabic),
              style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
              textAlign: TextAlign.center,
            ),
          ),
          VerticalSpace.small(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.xLargeSpace),
            child: Text(
              FavoritesNotesStrings.emptyNotesSubtitle(isArabic),
              style: AppStyles.small.copyWith(color: colors.natural, height: 1.6),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }

    _ensureBatchLoaded();

    return FutureBuilder<Map<String, ({HadithBookEntity bookShell, HadithEntity hadith})>>(
      future: _batchFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final map = snapshot.data!;
        final resolved = [
          for (final n in notesList)
            if (map.containsKey('${n.bookId}_${n.hadithId}')) map['${n.bookId}_${n.hadithId}']!,
        ];
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          itemCount: resolved.length,
          padding: const EdgeInsets.only(top: 6, bottom: 20),
          itemBuilder: (context, i) {
            final item = resolved[i];
            return HadithCardItem(
              key: ValueKey('note_card_${item.hadith.bookId}_${item.hadith.id}'),
              index: i,
              hadith: item.hadith,
              hadithBookEntity: item.bookShell,
              showBookTitle: true,
              isPageView: false,
            );
          },
        );
      },
    );
  }
}
