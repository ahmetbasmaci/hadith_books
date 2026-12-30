import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/core.dart';
import '../../../../../features.dart';

class HadithViweBodyChapterItemsCards extends StatelessWidget {
  const HadithViweBodyChapterItemsCards({
    super.key,
    required this.hadithBookEntity,
    required this.chapterId,
    this.showBookTitle,
  });
  final HadithBookEntity hadithBookEntity;
  final int chapterId;
  final bool? showBookTitle;

  @override
  Widget build(BuildContext context) {
    final hadiths = hadithBookEntity.hadiths
        .where((element) => element.chapterId == chapterId)
        .toList(growable: false);
    final isWide = ResponsiveManager.isTablet(context);

    final listWidget = ScrollablePositionedListView(
      key: ValueKey('cards_ch_${hadithBookEntity.id}_$chapterId'),
      itemScrollController: context.read<HadithViewCubit>().hadithItemScrollController,
      itemPositionsListener: context.read<HadithViewCubit>().chapterItemPositionsListener,
      itemCount: hadiths.length,
      itemBuilder: (context, index) {
        final hadith = hadiths[index];
        return HadithCardItem(
          key: ValueKey('card_${hadith.bookId}_${hadith.id}'),
          index: index,
          hadith: hadith,
          hadithBookEntity: hadithBookEntity,
          showBookTitle: showBookTitle,
          isPageView: false,
        );
      },
    );

    if (!isWide) return listWidget;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
        child: listWidget,
      ),
    );
  }
}
