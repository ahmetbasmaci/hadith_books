import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/local/l10n.dart';
import '../../../../core/core.dart';
import '../../../../src/app_router.dart';
import '../../../features.dart';

class HomePageAppbarListTile extends StatelessWidget {
  const HomePageAppbarListTile({
    super.key,
    required this.showBackIcon,
    this.bookId,
  });
  final bool showBackIcon;
  final int? bookId;

  @override
  Widget build(BuildContext context) {
    final screenPadding = AppSizes.screenPadding;
    return SizedBox(
      height: AppSizes.appbarH(context).clamp(56.0, 72.0),
      width: context.width,
      child: Row(
        children: [
          if (showBackIcon) ...[
            SizedBox(width: AppSizes.xsmallSpace),
            const AppBackBtn(),
            SizedBox(width: AppSizes.xsmallSpace),
          ] else
            SizedBox(width: screenPadding),
          AnimatedEffectButton(
            color: context.themeColors.primary,
            onPressed: () {
              final link = AppConstants.appLink;
              final title = link.isNotEmpty
                  ? '${AppStrings.of(context).aboutAppDiscreption}\n$link'
                  : AppStrings.of(context).aboutAppDiscreption;
              ShareHelper.shareText(context, title);
            },
            child: Image.asset(AppImages.appLogo, width: AppSizes.icon + 4, height: AppSizes.icon + 4),
          ),
          HorizontalSpace.medium(),
          Expanded(
            child: Text(
              AppStrings.of(context).appDiscreption,
              style: AppStyles.normal.bold,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ..._trailing(context),
          SizedBox(width: AppSizes.xsmallSpace),
        ],
      ),
    );
  }

  List<Widget> _trailing(BuildContext context) {
    if (showBackIcon) {
      return [
        HadithViewPopupButton(
          showFontSizeOption: true,
          shoHadithViewTypeOption: false,
          bookId: bookId,
        ),
      ];
    }
    return [
      context.read<HomePageScreensCubit>().getSelectedScreenModel.appBarTrailing ?? const SizedBox.shrink(),
      IconButton(
        tooltip: context.isArabicLang ? 'مكتبة كتب الشروح' : 'Hadith Commentaries',
        icon: const Icon(Icons.auto_stories_rounded),
        color: context.themeColors.primary,
        onPressed: () => NavigatorHelper.pushNamed(AppRoutes.sharhManagerPage),
      ),
      BlocBuilder<HomePageScreensCubit, HomePageScreensState>(
        builder: (context, state) {
          return HadithHomeSearchIcon(
            key: key,
            searchInFavoritePage:
                context.read<HomePageScreensCubit>().getSelectedScreenModel.screenEnum == HomePageScreensEnum.favorite,
          );
        },
      ),
    ];
  }
}
