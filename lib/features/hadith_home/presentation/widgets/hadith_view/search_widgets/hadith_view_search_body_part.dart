import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/core.dart';
import '../../../../../features.dart';

class HadithViewSearchBodyPart extends StatefulWidget {
  const HadithViewSearchBodyPart({
    super.key,
    required this.hadithBookEntities,
    required this.selectedBookEnums,
    required this.searchText,
    this.onPickQuery,
    this.chapterId,
    this.allowedHadithKeys,
  });

  final String searchText;
  final List<HadithBookEntity> hadithBookEntities;
  final List<HadithBooksEnum> selectedBookEnums;
  final ValueChanged<String>? onPickQuery;
  final int? chapterId;
  final Set<String>? allowedHadithKeys;

  @override
  State<HadithViewSearchBodyPart> createState() => _HadithViewSearchBodyPartState();
}

class _HadithViewSearchBodyPartState extends State<HadithViewSearchBodyPart> {
  static const List<String> _arSuggestions = [
    'النية',
    'الصلاة',
    'الرحمة',
    'بر الوالدين',
    'الصبر',
    'الصدق',
  ];

  static const List<String> _enSuggestions = [
    'intention',
    'prayer',
    'mercy',
    'parents',
    'patience',
    'charity',
  ];

  List<String> _recentSearches = const [];

  @override
  void initState() {
    super.initState();
    _loadRecents();
  }

  @override
  void didUpdateWidget(covariant HadithViewSearchBodyPart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchText.trim().isNotEmpty && widget.searchText.trim().isEmpty) {
      _loadRecents();
    }
  }

  Future<void> _loadRecents() async {
    final items = await context.read<SearchCubit>().loadRecentSearches();
    if (mounted) {
      setState(() => _recentSearches = items);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.searchText.trim().isEmpty) {
      return _buildEmptySearchGuide(context);
    }

    return HadithViewBodySearchedItems(
      hadithBookEntities: widget.hadithBookEntities,
      selectedBookEnums: widget.selectedBookEnums,
      // Preserve trailing space so SearchDataSource detects exact-word lock (e.g. "الهم ").
      searchText: widget.searchText,
      chapterId: widget.chapterId,
      allowedHadithKeys: widget.allowedHadithKeys,
    );
  }

  Widget _buildEmptySearchGuide(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    final suggestions = isArabic ? _arSuggestions : _enSuggestions;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.all(AppSizes.screenPadding * 1.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_recentSearches.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.all(AppSizes.mediumSpace + 2),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                border: Border.all(color: colors.natural.withValues(alpha: 0.18)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.history_rounded, size: 18, color: colors.secondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          isArabic ? 'عمليات البحث الأخيرة' : 'Recent Searches',
                          style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          foregroundColor: colors.natural,
                        ),
                        onPressed: () async {
                          await context.read<SearchCubit>().clearRecentSearches();
                          if (mounted) setState(() => _recentSearches = const []);
                        },
                        child: Text(isArabic ? 'مسح الكل' : 'Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final q in _recentSearches)
                        InputChip(
                          label: Text(q, style: AppStyles.xSmall.bold.copyWith(color: colors.onBackground)),
                          onPressed: widget.onPickQuery == null ? null : () => widget.onPickQuery!(q),
                          onDeleted: () async {
                            await context.read<SearchCubit>().removeRecentSearch(q);
                            if (mounted) {
                              setState(() {
                                _recentSearches = _recentSearches.where((e) => e != q).toList();
                              });
                            }
                          },
                          deleteIconColor: colors.natural,
                          backgroundColor: colors.background,
                          side: BorderSide(color: colors.natural.withValues(alpha: 0.22)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            VerticalSpace.medium(),
          ],
          Container(
            padding: EdgeInsets.all(AppSizes.largeSpace + 4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSizes.borderRadius),
              border: Border.all(color: colors.natural.withValues(alpha: 0.18)),
            ),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: context.isDark ? 0.2 : 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.search_rounded, size: 30, color: colors.primary),
                ),
                VerticalSpace.medium(),
                Text(
                  isArabic ? 'ابحث في موسوعة الأحاديث' : 'Search Hadith Encyclopedia',
                  style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: AppSizes.xsmallSpace),
                Text(
                  isArabic
                      ? 'اكتب كلمة أو جملة أو معنى أو رقم الحديث للعثور على الأحاديث فوراً'
                      : 'Type a word, phrase, topic, or hadith number for instant results',
                  style: AppStyles.small.copyWith(color: colors.natural, height: 1.6),
                  textAlign: TextAlign.center,
                ),
                VerticalSpace.large(),
                Wrap(
                  spacing: AppSizes.smallSpace,
                  runSpacing: AppSizes.smallSpace,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final chipText in suggestions)
                      ActionChip(
                        label: Text(
                          chipText,
                          style: AppStyles.small.bold.copyWith(color: colors.primary),
                        ),
                        backgroundColor: colors.primary.withValues(alpha: context.isDark ? 0.16 : 0.08),
                        side: BorderSide(color: colors.primary.withValues(alpha: 0.25)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 6),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSizes.smallSpace,
                          vertical: AppSizes.xsmallSpace,
                        ),
                        onPressed: widget.onPickQuery == null ? null : () => widget.onPickQuery!(chipText),
                      ),
                  ],
                ),
              ],
            ),
          ),
          VerticalSpace.medium(),
          Text(
            isArabic
                ? 'عدد الكتب المحددة للبحث: ${widget.selectedBookEnums.length}'
                : 'Selected books: ${widget.selectedBookEnums.length}',
            style: AppStyles.small.copyWith(color: colors.natural),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
