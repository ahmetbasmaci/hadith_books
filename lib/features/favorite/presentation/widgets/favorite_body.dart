import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import '../../../features.dart';

class FavoriteBody extends StatelessWidget {
  const FavoriteBody({super.key, required this.hadithBookEntities});

  final List<HadithBookEntity> hadithBookEntities;
  @override
  Widget build(BuildContext context) {
    return _zikrCards(context);
  }

  Widget _zikrCards(BuildContext context) {
    var hadiths = hadithBookEntities.expand((element) => element.hadiths).toList();
    if (hadiths.isEmpty) {
      final isArabic = context.isArabicLang;
      final colors = context.themeColors;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: [
          SizedBox(height: context.height * 0.2),
          Icon(
            Icons.favorite_border_rounded,
            size: 64,
            color: colors.natural.withValues(alpha: 0.45),
          ),
          VerticalSpace.medium(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.largeSpace),
            child: Text(
              isArabic ? 'لا توجد أحاديث في المفضلة بعد' : 'No favorite hadiths yet',
              style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
              textAlign: TextAlign.center,
            ),
          ),
          VerticalSpace.small(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.xLargeSpace),
            child: Text(
              isArabic
                  ? 'اضغط على أيقونة القلب داخل أي حديث لحفظه هنا والعودة إليه بسهولة.'
                  : 'Tap the heart icon on any hadith to save it here for quick access.',
              style: AppStyles.small.copyWith(color: colors.natural, height: 1.6),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }
    return OpacityLayer(
      useTopOpacityContainer: true,
      useBottomOpacityContainer: false,
      child: AppScrollbar(
        controller: context.read<SettingsCubit>().scrollController,
        child: ListView.builder(
          controller: context.read<SettingsCubit>().scrollController,
          key: context.read<FavoriteCubit>().listKey,
          itemCount: hadiths.length,
          // shrinkWrap: true,
          physics: const BouncingScrollPhysics(),

          itemBuilder: (context, i) {
            var hadith = hadiths[i];
            var hadithBoolEntity = hadithBookEntities.firstWhere((element) => element.id == hadith.bookId);
            return HadithCardItem(
              index: i,
              hadith: hadiths[i],
              hadithBookEntity: hadithBoolEntity,
              showBookTitle: true,
              afterFavoritePressed: (isFavorite) => context.read<FavoriteCubit>().removeItemFromList(hadith),
              isPageView: false,
            );
          },
        ),
      ),
    );
  }
}
