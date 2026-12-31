import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

/// Represents a sub-chapter (`باب`) nested beneath a main book chapter (`كتاب`).
class ChapterBabGroup {
  final String arabic;
  final String english;
  final int firstHadithId;
  final int lastHadithId;
  final int count;

  const ChapterBabGroup({
    required this.arabic,
    required this.english,
    required this.firstHadithId,
    required this.lastHadithId,
    required this.count,
  });

  String title(bool isArabic) {
    if (isArabic) return arabic.isNotEmpty ? arabic : english;
    return english.isNotEmpty ? english : arabic;
  }
}

/// Editorial, searchable Chapters -> Expandable Babs drawer index.
/// All chapters start collapsed by default; tapping a chapter with babs expands its sub-babs.
class DrawerChaptersPart extends StatefulWidget {
  const DrawerChaptersPart({
    super.key,
    required this.hadithBooksEnum,
    required this.hadithBookFullModel,
    required this.selectedChapterId,
  });

  final HadithBooksEnum hadithBooksEnum;
  final HadithBookFullModel hadithBookFullModel;
  final int selectedChapterId;

  @override
  State<DrawerChaptersPart> createState() => _DrawerChaptersPartState();
}

class _DrawerChaptersPartState extends State<DrawerChaptersPart> {
  final TextEditingController _filterCtr = TextEditingController();
  final Set<int> _expandedChapterIds = {};
  String _query = '';

  Map<int, List<HadithEntity>> _chapterHadiths = const {};
  Map<int, List<ChapterBabGroup>> _chapterBabs = const {};

  @override
  void initState() {
    super.initState();
    _indexBookChaptersAndBabs();
  }

  @override
  void didUpdateWidget(covariant DrawerChaptersPart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hadithBookFullModel.hadithBook.id !=
        widget.hadithBookFullModel.hadithBook.id) {
      _expandedChapterIds.clear();
      _indexBookChaptersAndBabs();
    }
  }

  @override
  void dispose() {
    _filterCtr.dispose();
    super.dispose();
  }

  void _indexBookChaptersAndBabs() {
    final book = widget.hadithBookFullModel.hadithBook;
    final byChapter = <int, List<HadithEntity>>{};
    for (final h in book.hadiths) {
      byChapter.putIfAbsent(h.chapterId, () => <HadithEntity>[]).add(h);
    }

    final babsByChapter = <int, List<ChapterBabGroup>>{};
    for (final ch in book.chapters) {
      final list = byChapter[ch.id];
      if (list == null || list.isEmpty) continue;

      final chArNorm = ch.arabic.normalizeArabicForSearch;
      final chEnNorm = ch.english.normalizeEnglishForSearch;

      final groups = <ChapterBabGroup>[];
      String? currentKey;
      String curAr = '';
      String curEn = '';
      int firstId = 0;
      int lastId = 0;
      int cnt = 0;

      void flush() {
        if (currentKey != null && cnt > 0) {
          groups.add(
            ChapterBabGroup(
              arabic: curAr,
              english: curEn,
              firstHadithId: firstId,
              lastHadithId: lastId,
              count: cnt,
            ),
          );
        }
        currentKey = null;
        cnt = 0;
      }

      for (final h in list) {
        final bAr = h.babArabic.trim();
        final bEn = h.babEnglish.trim();
        if (bAr.isEmpty && bEn.isEmpty) continue;

        // Skip redundant bab that merely repeats the chapter title
        final sameAsChapter =
            (bAr.isNotEmpty && bAr.normalizeArabicForSearch == chArNorm) &&
            (bEn.isEmpty || bEn.normalizeEnglishForSearch == chEnNorm);
        if (sameAsChapter) continue;

        final key = '$bAr|$bEn';
        if (key == currentKey) {
          lastId = h.id;
          cnt++;
        } else {
          flush();
          currentKey = key;
          curAr = bAr;
          curEn = bEn;
          firstId = h.id;
          lastId = h.id;
          cnt = 1;
        }
      }
      flush();
      babsByChapter[ch.id] = groups;
    }

    _chapterHadiths = byChapter;
    _chapterBabs = babsByChapter;
  }

  void _toggleChapterExpanded(int chapterId) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_expandedChapterIds.contains(chapterId)) {
        _expandedChapterIds.remove(chapterId);
      } else {
        _expandedChapterIds.add(chapterId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final allChapters = widget.hadithBookFullModel.hadithBook.chapters;
    final trimmed = _query.trim();
    final qNorm = trimmed.normalizeForSearch(isArabic: isArabic);

    final filteredEntries = <({int origIdx, ChapterEntity chapter, List<ChapterBabGroup> babs, bool autoExpand})>[];

    for (int i = 0; i < allChapters.length; i++) {
      final ch = allChapters[i];
      final chHadiths = _chapterHadiths[ch.id];
      if (chHadiths == null || chHadiths.isEmpty) continue;
      final allBabs = _chapterBabs[ch.id] ?? const <ChapterBabGroup>[];

      if (trimmed.isEmpty) {
        filteredEntries.add((origIdx: i, chapter: ch, babs: allBabs, autoExpand: false));
      } else {
        final numMatch = '${ch.id}'.contains(trimmed);
        final chTitle = (isArabic ? ch.arabic : ch.english).normalizeForSearch(isArabic: isArabic);
        final chMatch = numMatch || (qNorm.isNotEmpty && chTitle.contains(qNorm));

        final matchingBabs = qNorm.isEmpty
            ? const <ChapterBabGroup>[]
            : allBabs.where((b) {
                final bTitle = b.title(isArabic).normalizeForSearch(isArabic: isArabic);
                return bTitle.contains(qNorm) || '${b.firstHadithId}'.contains(trimmed);
              }).toList(growable: false);

        if (chMatch || matchingBabs.isNotEmpty) {
          filteredEntries.add((
            origIdx: i,
            chapter: ch,
            babs: matchingBabs.isNotEmpty ? matchingBabs : allBabs,
            autoExpand: matchingBabs.isNotEmpty,
          ));
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Row(
            children: [
              Text(
                ReadingStrings.chaptersIndexTitle(isArabic),
                style: AppStyles.xSmall.bold.copyWith(color: colors.onBackground),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: context.isDark ? 0.18 : 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${filteredEntries.length}',
                  style: AppStyles.xSmall.bold.copyWith(color: colors.primary, fontSize: 10.5),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: TextField(
            controller: _filterCtr,
            style: AppStyles.small.copyWith(color: colors.onBackground),
            decoration: InputDecoration(
              isDense: true,
              hintText: ReadingStrings.filterChaptersHint(isArabic),
              hintStyle: AppStyles.xSmall.copyWith(color: colors.natural),
              prefixIcon: Icon(Icons.search_rounded, size: 18, color: colors.natural),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 16),
                      onPressed: () {
                        _filterCtr.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.natural.withValues(alpha: 0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.natural.withValues(alpha: 0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.primary.withValues(alpha: 0.6), width: 1.1),
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: filteredEntries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded, size: 36, color: colors.natural.withValues(alpha: 0.5)),
                        const SizedBox(height: 8),
                        Text(
                          ReadingStrings.noMatchingChapters(isArabic),
                          style: AppStyles.small.copyWith(color: colors.natural),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : trimmed.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                      child: ScrollablePositionedListView(
                        itemScrollController: context.read<HadithViewCubit>().chapterItemScrollController,
                        itemCount: filteredEntries.length,
                        itemBuilder: (context, idx) {
                          final entry = filteredEntries[idx];
                          final chId = entry.chapter.id;
                          return HadithChapterListItem(
                            hadithBooksEnum: widget.hadithBooksEnum,
                            hadithBookFullModel: widget.hadithBookFullModel,
                            selectedChapterId: widget.selectedChapterId,
                            index: entry.origIdx,
                            chapterHadiths: _chapterHadiths[chId] ?? const [],
                            babs: entry.babs,
                            isExpanded: _expandedChapterIds.contains(chId),
                            onToggleExpand: () => _toggleChapterExpanded(chId),
                          );
                        },
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredEntries.length,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                      itemBuilder: (context, idx) {
                        final entry = filteredEntries[idx];
                        final chId = entry.chapter.id;
                        return HadithChapterListItem(
                          hadithBooksEnum: widget.hadithBooksEnum,
                          hadithBookFullModel: widget.hadithBookFullModel,
                          selectedChapterId: widget.selectedChapterId,
                          index: entry.origIdx,
                          chapterHadiths: _chapterHadiths[chId] ?? const [],
                          babs: entry.babs,
                          isExpanded: entry.autoExpand || _expandedChapterIds.contains(chId),
                          onToggleExpand: () => _toggleChapterExpanded(chId),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
