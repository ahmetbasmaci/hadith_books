import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/core.dart';
import '../../../../../src/app_router.dart';
import '../../../../../src/injection_manager.dart';
import '../../../../features.dart';

class _BookCategory {
  final String Function(bool isArabic) titleBuilder;
  final List<HadithBooksEnum> books;

  const _BookCategory(this.titleBuilder, this.books);
}

class HadithHomeBody extends StatefulWidget {
  const HadithHomeBody({super.key});

  @override
  State<HadithHomeBody> createState() => _HadithHomeBodyState();
}

class _HadithHomeBodyState extends State<HadithHomeBody> {
  static final List<_BookCategory> _categories = [
    _BookCategory(
      HomeStrings.categorySahihayn,
      const [HadithBooksEnum.bukhari, HadithBooksEnum.muslim],
    ),
    _BookCategory(
      HomeStrings.categorySunan,
      const [
        HadithBooksEnum.abudawud,
        HadithBooksEnum.tirmidhi,
        HadithBooksEnum.nasai,
        HadithBooksEnum.ibnmajah,
      ],
    ),
    _BookCategory(
      HomeStrings.categoryMusnads,
      const [
        HadithBooksEnum.malik,
        HadithBooksEnum.ahmed,
        HadithBooksEnum.darimi,
      ],
    ),
    _BookCategory(
      HomeStrings.categoryVirtues,
      const [
        HadithBooksEnum.riyadAssalihin,
        HadithBooksEnum.bulughAlmaram,
        HadithBooksEnum.aladabAlmufrad,
        HadithBooksEnum.shamailMuhammadiyah,
        HadithBooksEnum.nawawi40,
        HadithBooksEnum.qudsi40,
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _syncDailyWidget();
  }

  Future<void> _syncDailyWidget() async {
    try {
      final entry = await InjectionManager.instance.dailyHadithService.getTodayHadith();
      if (entry != null) {
        await InjectionManager.instance.dailyWidgetService.syncTodayHadith(entry);
      }
    } catch (_) {
      // Non-critical background sync for the Android home screen widget.
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isWide = ResponsiveManager.isTablet(context);

    return Column(
      children: [
        BlocBuilder<HadithHomeCubit, HadithHomeState>(
          builder: (context, state) {
            return state is HadithHomeLoading ? const AppLinearProgressindicator() : const SizedBox.shrink();
          },
        ),
        Expanded(
          child: AppScrollbar(
            controller: context.read<HadithHomeCubit>().scrollController,
            child: ListView(
              controller: context.read<HadithHomeCubit>().scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(top: 12, bottom: 28),
              children: [
                HomeSearchBarWidget(
                  onTap: () => context.read<HadithHomeCubit>().searchBtnPressed(),
                ),
                const SizedBox(height: 10),
                _buildQuickActionStrip(context, isArabic),
                for (int i = 0; i < _categories.length; i++) ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.screenPadding,
                      i == 0 ? 16 : 22,
                      AppSizes.screenPadding,
                      10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 18,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _categories[i].titleBuilder(isArabic),
                            style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                          ),
                        ),
                        Text(
                          HomeStrings.booksCountBadge(_categories[i].books.length, isArabic),
                          style: AppStyles.xSmall.copyWith(color: colors.natural),
                        ),
                      ],
                    ),
                  ),
                  if (isWide)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _categories[i].books.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 112,
                        ),
                        itemBuilder: (_, idx) => HadithBookItemBtn(
                          hadithBooksEnum: _categories[i].books[idx],
                        ),
                      ),
                    )
                  else
                    for (final book in _categories[i].books)
                      Padding(
                        padding: EdgeInsets.only(
                          left: AppSizes.screenPadding,
                          right: AppSizes.screenPadding,
                          bottom: 12,
                        ),
                        child: HadithBookItemBtn(hadithBooksEnum: book),
                      ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionStrip(BuildContext context, bool isArabic) {
    final colors = context.themeColors;
    final isDark = context.isDark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
      child: Column(
        children: [
          // Sleek 1-line compact Resume Pill (shown ONLY when the user has previously opened a book)
          BlocBuilder<ReadingGoalCubit, ReadingGoalState>(
            builder: (context, goalState) {
              final lastBook = goalState.lastOpenedBook;
              if (lastBook == null) return const SizedBox.shrink();
              final lastId = context.read<HadithHomeCubit>().getLastReadedHadithId(lastBook);
              if (lastId <= 0) return const SizedBox.shrink();

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => NavigatorHelper.pushNamed(
                      AppRoutes.hadithsViewPage,
                      arguments: {'bookId': '${lastBook.bookId}', 'hadithId': '$lastId'},
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colors.secondary.withValues(alpha: isDark ? 0.32 : 0.2),
                          width: 0.9,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.history_rounded, size: 18, color: colors.secondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${HomeStrings.continueReadingTitle(isArabic)}: ${lastBook.bookName} • #$lastId',
                              style: AppStyles.xSmall.bold.copyWith(color: colors.onBackground),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_forward_ios_rounded, size: 13, color: colors.secondary),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Clean Thematic Topic Explorer Pill
          Material(
            color: colors.primary.withValues(alpha: isDark ? 0.16 : 0.08),
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => NavigatorHelper.pushNamed(AppRoutes.topicsPage),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: isDark ? 0.34 : 0.24),
                    width: 0.9,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.account_tree_rounded, size: 18, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${TopicsStrings.entryTitle(isArabic)} — ${TopicsStrings.entrySubtitle(isArabic)}',
                        style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, size: 13, color: colors.primary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
