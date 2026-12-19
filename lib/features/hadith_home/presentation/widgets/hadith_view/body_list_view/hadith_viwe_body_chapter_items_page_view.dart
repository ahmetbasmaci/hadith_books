import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../features.dart';

class HadithViweBodyChapterItemsPageView extends StatelessWidget {
  const HadithViweBodyChapterItemsPageView({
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
    final hadiths = hadithBookEntity.hadiths;
    if (hadiths.isEmpty) return const SizedBox.shrink();

    final viewCubit = context.read<HadithViewCubit>();

    return Column(
      children: [
        BlocBuilder<HadithViewCubit, HadithViewState>(
          buildWhen: (prev, curr) {
            if (prev is HadithViewLoaded && curr is HadithViewLoaded) {
              return prev.pageIndex != curr.pageIndex;
            }
            return true;
          },
          builder: (context, state) {
            return Align(
              alignment: Alignment.topCenter,
              child: HadithViewPageSliderContainer(
                startIndex: hadiths.first.id.toDouble(),
                endIndex: hadiths.length.toDouble(),
              ),
            );
          },
        ),
        Expanded(
          child: PageView.builder(
            controller: viewCubit.hadithPageViewController,
            itemCount: hadiths.length,
            allowImplicitScrolling: false,
            onPageChanged: (int index) {
              viewCubit.onPageChanged(index, hadithBookEntity);
            },
            itemBuilder: (BuildContext context, int index) {
              return HadithCardItem(
                key: ValueKey('hadith_${hadithBookEntity.id}_${hadiths[index].id}'),
                index: index,
                hadith: hadiths[index],
                hadithBookEntity: hadithBookEntity,
                showBookTitle: showBookTitle,
                isPageView: true,
              );
            },
          ),
        ),
      ],
    );
  }
}
