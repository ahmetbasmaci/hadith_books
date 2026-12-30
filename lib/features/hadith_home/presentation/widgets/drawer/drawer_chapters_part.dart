import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

/// Searchable chapters drawer list with a properly disposed ScrollController.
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
  String _query = '';

  @override
  void dispose() {
    _filterCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final allChapters = widget.hadithBookFullModel.hadithBook.chapters;

    final filtered = _query.trim().isEmpty
        ? allChapters
        : allChapters.where((ch) {
            final q = _query.trim().normalizeForSearch(isArabic: isArabic);
            final numMatch = '${ch.id}'.contains(_query.trim());
            final title = (isArabic ? ch.arabic : ch.english).normalizeForSearch(isArabic: isArabic);
            return numMatch || (q.isNotEmpty && title.contains(q));
          }).toList(growable: false);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.mediumSpace,
            AppSizes.smallSpace,
            AppSizes.mediumSpace,
            AppSizes.xsmallSpace,
          ),
          child: TextField(
            controller: _filterCtr,
            style: AppStyles.small.copyWith(color: colors.onBackground),
            decoration: InputDecoration(
              isDense: true,
              hintText: isArabic ? 'ابحث في الأبواب...' : 'Filter chapters...',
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.natural.withValues(alpha: 0.22)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.natural.withValues(alpha: 0.22)),
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: _query.trim().isEmpty
              ? ScrollablePositionedListView(
                  itemScrollController: context.read<HadithViewCubit>().chapterItemScrollController,
                  itemCount: allChapters.length,
                  itemBuilder: (context, index) => HadithChapterListItem(
                    hadithBooksEnum: widget.hadithBooksEnum,
                    hadithBookFullModel: widget.hadithBookFullModel,
                    selectedChapterId: widget.selectedChapterId,
                    index: index,
                  ),
                )
              : ListView.builder(
                  itemCount: filtered.length,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, i) {
                    final ch = filtered[i];
                    final origIdx = allChapters.indexWhere((c) => c.id == ch.id);
                    if (origIdx < 0) return const SizedBox.shrink();
                    return HadithChapterListItem(
                      hadithBooksEnum: widget.hadithBooksEnum,
                      hadithBookFullModel: widget.hadithBookFullModel,
                      selectedChapterId: widget.selectedChapterId,
                      index: origIdx,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
