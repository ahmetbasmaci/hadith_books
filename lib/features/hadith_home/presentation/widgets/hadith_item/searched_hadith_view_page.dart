import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/src/app_router.dart';

import '../../../../features.dart';

class SearchedHadithViewPage extends StatelessWidget {
  const SearchedHadithViewPage({
    super.key,
    required this.hadith,
    required this.searchText,
    this.highlightTerms,
  });

  final HadithEntity hadith;
  final String searchText;
  final List<String>? highlightTerms;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final bookEnum = HadithBooksEnum.fromBookId(hadith.bookId) ?? HadithBooksEnum.bukhari;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HomePageAppbarListTile(
              showBackIcon: true,
              bookId: hadith.bookId,
            ),
            Expanded(
              child: FutureBuilder<HadithBookFullModel>(
                future: context.read<HadithHomeCubit>().getBookOverview(bookEnum),
                builder: (BuildContext context, AsyncSnapshot<HadithBookFullModel> snapshot) {
                  if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
                    return HadithCardItem.tempData(isPageView: true);
                  }
                  final bookShell = snapshot.data!.hadithBook;
                  return HadithCardItem(
                    index: -1,
                    hadith: hadith,
                    hadithBookEntity: bookShell,
                    showBookTitle: true,
                    isPageView: true,
                    searchText: searchText,
                    highlightTerms: highlightTerms,
                    isSearchedItemView: true,
                  );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.smallSpace,
                AppSizes.screenPadding,
                AppSizes.smallSpace + 4,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(color: colors.natural.withValues(alpha: 0.16), width: 0.7),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.primary.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => NavigatorHelper.pushNamed(
                    AppRoutes.hadithsViewPage,
                    arguments: {
                      'bookId': '${hadith.bookId}',
                      'hadithId': '${hadith.id}',
                    },
                  ),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(
                    TopicsStrings.openInBook(isArabic),
                    style: AppStyles.small.bold.copyWith(color: colors.primary),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
