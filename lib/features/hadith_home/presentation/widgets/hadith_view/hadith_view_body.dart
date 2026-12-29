import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

class HadithViewBody extends StatelessWidget {
  const HadithViewBody({
    super.key,
    required this.hadithBooksEnum,
    required this.hadithBookEntity,
    required this.chapterId,
    required this.isTempData,
  });

  final HadithBooksEnum hadithBooksEnum;
  final HadithBookEntity hadithBookEntity;
  final int chapterId;
  final bool isTempData;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: context.read<HadithViewCubit>().scaffoldKey,
      drawer: HadithViewDrawer(hadithBooksEnum: hadithBooksEnum),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.xsmallSpace, vertical: AppSizes.xsmallSpace),
              decoration: BoxDecoration(
                color: context.themeColors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: context.themeColors.natural.withValues(alpha: 0.16),
                    width: 0.7,
                  ),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Skeleton.keep(child: AppBackBtn()),
                  Skeleton.shade(
                    child: IconButton(
                      onPressed: () => context.read<HadithViewCubit>().scaffoldKey.currentState?.openDrawer(),
                      icon: AppIcons.menu,
                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    ),
                  ),
                  SizedBox(width: AppSizes.xsmallSpace),
                  Expanded(
                    child: Text(
                      HadithLocalizationHelper.getBookName(hadithBookEntity),
                      style: AppStyles.normal.bold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (context.isArabicLang) const Skeleton.keep(child: SanadToggleChip()),
                  Skeleton.shade(child: SearchBtn(hadithBookEntity: hadithBookEntity)),
                  Skeleton.keep(
                    child: HadithViewPopupButton(
                      showFontSizeOption: true,
                      shoHadithViewTypeOption: true,
                      bookId: hadithBooksEnum.bookId,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<ChangeHadithViewTypeCubit, ChangeHadithViewTypeState>(
                builder: (context, state) {
                  return state.hadithViewTypeEnum == HadithViewTypeEnum.scrolllable
                      ? OpacityLayer(
                          useTopOpacityContainer: true,
                          useBottomOpacityContainer: false,
                          useBottomnavigationBarMargin: false,
                          child: HadithViewBodyCards(
                            isTempData: isTempData,
                            hadithBookEntity: hadithBookEntity,
                            chapterId: chapterId,
                          ),
                        )
                      : HadithViewBodyPageView(
                          isTempData: isTempData,
                          hadithBookEntity: hadithBookEntity,
                          chapterId: chapterId,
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
