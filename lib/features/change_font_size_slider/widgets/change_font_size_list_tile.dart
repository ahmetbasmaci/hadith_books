import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/local/l10n.dart';
import '../../../core/core.dart';
import '../../features.dart';

class ChangeFontSizeListTile extends StatelessWidget {
  const ChangeFontSizeListTile({super.key, required this.useShasow});
  final bool useShasow;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SettingsListTileItem<Brightness>.customTrailing(
          title: AppStrings.of(context).fontSize,
          subtitle: AppStrings.of(context).fontSizeSubtitle,
          leading: AppIcons.fontSize,
          iconColor: Colors.deepOrangeAccent,
          cutomTrailing: const SizedBox(
            height: 20,
            width: 150,
            child: ChangeFontSizeSlider(),
          ),
          useShadow: useShasow,
        ),
        const _HadithTypographyPreviewCard(),
      ],
    );
  }
}

class _HadithTypographyPreviewCard extends StatelessWidget {
  const _HadithTypographyPreviewCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;

    return BlocBuilder<ChangeFontSizeSliderCubit, ChangeFontSizeSliderState>(
      builder: (context, sizeState) {
        return BlocBuilder<ChangeHadithFontStyleCubit, ChangeHadithFontStyleState>(
          builder: (context, fontState) {
            return Container(
              width: double.infinity,
              margin: EdgeInsets.only(
                left: AppSizes.screenPadding,
                right: AppSizes.screenPadding,
                top: AppSizes.smallSpace,
              ),
              padding: EdgeInsets.all(AppSizes.mediumSpace + 2),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.22),
                  width: 0.9,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: context.isDark ? 0.22 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_fix_high_rounded, size: 14, color: colors.primary),
                      const SizedBox(width: 6),
                      Text(
                        ReadingStrings.previewLabel(isArabic),
                        style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: context.isDark ? 0.2 : 0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${sizeState.fontSize.toInt()} pt',
                          style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSizes.smallSpace),
                  HadithContent(
                    content: ReadingStrings.previewHadith(isArabic),
                    searchText: '',
                    useReadMoreProp: false,
                    useSelectible: false,
                    isPageView: true,
                    forceArabicParsing: isArabic,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
