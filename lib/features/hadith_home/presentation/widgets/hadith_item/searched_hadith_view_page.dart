import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';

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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HomePageAppbarListTile(
              showBackIcon: true,
              bookId: hadith.bookId,
            ),
            Expanded(
              child: FutureBuilder<HadithBookEntity>(
                future: context
                    .read<HadithHomeCubit>()
                    .getHadithBook(HadithBooksEnum.values.firstWhere((e) => e.bookId == hadith.bookId)),
                builder: (BuildContext context, AsyncSnapshot<HadithBookEntity> snapshot) {
                  if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
                    return HadithCardItem.tempData(isPageView: true);
                  }
                  final hadithBookEntity = snapshot.data!;
                  return HadithCardItem(
                    index: -1,
                    hadith: hadith,
                    hadithBookEntity: hadithBookEntity,
                    showBookTitle: true,
                    isPageView: true,
                    searchText: searchText,
                    highlightTerms: highlightTerms,
                    isSearchedItemView: true,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
