import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/core.dart';
import '../../../../src/app_router.dart';
import '../../../features.dart';

/// Categorized Settings Hub — each domain opens in its own clean nested sub-page.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSizes.screenPadding,
        AppSizes.mediumSpace,
        AppSizes.screenPadding,
        AppSizes.xxLargeSpace,
      ),
      child: Column(
        children: [
          SettingsCategoryCard(
            icon: Icons.palette_outlined,
            iconColor: colors.primary,
            title: SettingsStrings.appearanceTitle(isArabic),
            subtitle: SettingsStrings.appearanceSubtitle(isArabic),
            onTap: () => NavigatorHelper.pushNamed(AppRoutes.settingsAppearancePage),
          ),
          const SizedBox(height: 12),
          SettingsCategoryCard(
            icon: Icons.chrome_reader_mode_outlined,
            iconColor: colors.gradeSahih,
            title: SettingsStrings.readingTitle(isArabic),
            subtitle: SettingsStrings.readingSubtitle(isArabic),
            onTap: () => NavigatorHelper.pushNamed(AppRoutes.settingsReadingPage),
          ),
          const SizedBox(height: 12),
          SettingsCategoryCard(
            icon: Icons.verified_user_outlined,
            iconColor: colors.secondary,
            title: SettingsStrings.scholarlyTitle(isArabic),
            subtitle: SettingsStrings.scholarlySubtitle(isArabic),
            onTap: () => NavigatorHelper.pushNamed(AppRoutes.settingsScholarlyPage),
          ),
          const SizedBox(height: 12),
          SettingsCategoryCard(
            icon: Icons.notifications_active_outlined,
            iconColor: colors.warning,
            title: SettingsStrings.notificationsTitle(isArabic),
            subtitle: SettingsStrings.notificationsSubtitle(isArabic),
            onTap: () => NavigatorHelper.pushNamed(AppRoutes.settingsNotificationsPage),
          ),
          const SizedBox(height: 12),
          SettingsCategoryCard(
            icon: Icons.privacy_tip_outlined,
            iconColor: colors.natural,
            title: SettingsStrings.privacyPolicyTitle(isArabic),
            subtitle: SettingsStrings.privacyPolicySubtitle(isArabic),
            trailingIcon: Icons.open_in_new_rounded,
            onTap: () async {
              final uri = Uri.parse(AppConstants.privacyPolicyUrl);
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (e) {
                PrinterHelper.printError('Privacy policy launch error: $e');
              }
            },
          ),
        ],
      ),
    );
  }
}
