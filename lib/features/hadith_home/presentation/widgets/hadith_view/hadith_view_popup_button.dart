import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/features/features.dart';
import 'package:hadith_books/src/app_router.dart';

class HadithViewPopupButton extends StatelessWidget {
  const HadithViewPopupButton({
    super.key,
    required this.showFontSizeOption,
    required this.shoHadithViewTypeOption,
    this.bookId,
  });
  final bool showFontSizeOption;
  final bool shoHadithViewTypeOption;
  final int? bookId;
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<PopupMenuEntry>(
      color: context.themeColors.background,
      onSelected: (value) {
        PrinterHelper.print('PopupMenuItem clicked value: $value');
      },
      icon: AppIcons.optinosVertical,
      // iconColor: context.themeColors.primary,
      itemBuilder: (context) {
        bool showExpandCollapceAllBtn =
            context.read<ChangeHadithViewTypeCubit>().state.hadithViewTypeEnum == HadithViewTypeEnum.scrolllable;
        return [
          //! Font Size
          if (showFontSizeOption)
            const PopupMenuItem(
              onTap: null,
              value: null,
              child: ChangeFontSizeSliderWithText(),
            ),

          //! Font Style
          if (showFontSizeOption)
            const PopupMenuItem(
              onTap: null,
              value: null,
              child: ChangeHadithFontStyleItem(),
            ),

          //! Hadith View
          if (shoHadithViewTypeOption)
            const PopupMenuItem(
              // value: 1,
              onTap: null,
              value: null,
              // enabled: false,
              child: ChangeHadithViewItem(),
              // child: ChangeHadithViewTypeListTile(onlyTitle: true),
            ),

          //! Expand Texts
          if (shoHadithViewTypeOption && showExpandCollapceAllBtn)
            const PopupMenuItem(
              onTap: null,
              value: null,
              child: ExpandAllTextsOption(),
            ),

          const PopupMenuDivider(),

          //! Grading Methodology & References
          PopupMenuItem(
            value: null,
            onTap: () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                NavigatorHelper.pushNamed(
                  AppRoutes.gradingMethodologyPage,
                  extra: bookId,
                );
              });
            },
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 20,
                  color: context.themeColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    GradingMethodologyStrings.popupMenuTitle(context.isArabicLang),
                    style: AppStyles.small.bold.copyWith(
                      color: context.themeColors.onBackground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ];
      },
    );
  }
}
