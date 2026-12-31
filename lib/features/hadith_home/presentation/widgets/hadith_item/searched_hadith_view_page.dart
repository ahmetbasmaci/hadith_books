import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/src/app_router.dart';

import '../../../../features.dart';

class SearchedHadithViewPage extends StatefulWidget {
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
  State<SearchedHadithViewPage> createState() => _SearchedHadithViewPageState();
}

class _SearchedHadithViewPageState extends State<SearchedHadithViewPage> {
  late Future<HadithBookFullModel> _overviewFuture;

  @override
  void initState() {
    super.initState();
    _overviewFuture = _fetchOverview();
  }

  @override
  void didUpdateWidget(covariant SearchedHadithViewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hadith.bookId != widget.hadith.bookId) {
      _overviewFuture = _fetchOverview();
    }
  }

  Future<HadithBookFullModel> _fetchOverview() {
    final bookEnum = HadithBooksEnum.fromBookId(widget.hadith.bookId) ?? HadithBooksEnum.bukhari;
    return context.read<HadithHomeCubit>().getBookOverview(bookEnum);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            HomePageAppbarListTile(
              showBackIcon: true,
              bookId: widget.hadith.bookId,
            ),
            Expanded(
              child: FutureBuilder<HadithBookFullModel>(
                future: _overviewFuture,
                builder: (BuildContext context, AsyncSnapshot<HadithBookFullModel> snapshot) {
                  if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
                    return HadithCardItem.tempData(isPageView: true);
                  }
                  final bookShell = snapshot.data!.hadithBook;
                  return HadithCardItem(
                    index: -1,
                    hadith: widget.hadith,
                    hadithBookEntity: bookShell,
                    showBookTitle: true,
                    isPageView: true,
                    searchText: widget.searchText,
                    highlightTerms: widget.highlightTerms,
                    isSearchedItemView: true,
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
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
                      'bookId': '${widget.hadith.bookId}',
                      'hadithId': '${widget.hadith.id}',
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
