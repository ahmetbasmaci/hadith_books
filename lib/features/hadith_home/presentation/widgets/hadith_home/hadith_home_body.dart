import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/core.dart';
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
}
