import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/core.dart';
import '../../../../src/app_router.dart';
import '../../../features.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _body(context);
  }

  Widget _body(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: AppSizes.xxLargeSpace),
      child: Column(
        children: [
          VerticalSpace.small(),
          _sharhManagerCard(context),
          VerticalSpace.small(),
          const LocaleListTile(),
          VerticalSpace.small(),
          const ThemeListTile(),
          VerticalSpace.small(),
          const ChangeHadithViewTypeListTile(),
          _hadithViewType(),
          VerticalSpace.small(),
          const ChangeFontSizeListTile(useShasow: true),
          VerticalSpace.small(),
          _privacyPolicyCard(context),
        ],
      ),
    );
  }

  Widget _sharhManagerCard(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;

    return BlocBuilder<SharhCubit, SharhState>(
      builder: (context, state) {
        final total = SharhConfig.catalog.length;
        final subtitle = isArabic
            ? 'المحمّل: ${state.downloadedCount} من $total  •  تحميل وحذف الشروح'
            : 'Downloaded: ${state.downloadedCount}/$total  •  Download or remove';

        return Card(
          elevation: 3,
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius)),
            tileColor: colors.surface,
            leading: Icon(Icons.auto_stories_rounded, color: colors.primary),
            title: Text(
              isArabic ? 'مكتبة كتب الشروح' : 'Hadith Commentaries',
              style: AppStyles.small.bold.copyWith(color: colors.onBackground),
            ),
            subtitle: Text(
              subtitle,
              style: AppStyles.xSmall.copyWith(color: colors.natural),
            ),
            trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: colors.secondary),
            onTap: () => NavigatorHelper.pushNamed(AppRoutes.sharhManagerPage),
          ),
        );
      },
    );
  }

  BlocBuilder<ChangeHadithViewTypeCubit, ChangeHadithViewTypeState> _hadithViewType() {
    return BlocBuilder<ChangeHadithViewTypeCubit, ChangeHadithViewTypeState>(
      builder: (context, state) {
        if (context.read<ChangeHadithViewTypeCubit>().state.hadithViewTypeEnum == HadithViewTypeEnum.scrolllable) {
          return AnimatedSwicherTransition(
            child: Column(
              children: [
                VerticalSpace.small(),
                const ExpandAllTextsSettingsListTile(useShasow: true),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _privacyPolicyCard(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;

    return Card(
      elevation: 3,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius)),
        tileColor: colors.surface,
        leading: Icon(Icons.privacy_tip_outlined, color: colors.secondary),
        title: Text(
          isArabic ? 'سياسة الخصوصية' : 'Privacy Policy',
          style: AppStyles.small.bold.copyWith(color: colors.onBackground),
        ),
        subtitle: Text(
          isArabic ? 'الاطلاع على سياسة الخصوصية للتطبيق' : 'View the app privacy policy',
          style: AppStyles.xSmall.copyWith(color: colors.natural),
        ),
        trailing: Icon(Icons.open_in_new_rounded, size: 18, color: colors.secondary),
        onTap: () async {
          final uri = Uri.parse(AppConstants.privacyPolicyUrl);
          try {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } catch (e) {
            PrinterHelper.printError('Privacy policy launch error: $e');
          }
        },
      ),
    );
  }
}
