import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../../src/app_router.dart';
import '../../../features.dart';

/// Nested Settings sub-page for Hadith Commentaries Library, Grading Methodology & Backup.
class SettingsScholarlyPage extends StatelessWidget {
  const SettingsScholarlyPage({super.key});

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
          BlocBuilder<SharhCubit, SharhState>(
            builder: (context, state) {
              return SettingsCategoryCard(
                icon: Icons.auto_stories_rounded,
                iconColor: colors.primary,
                title: SettingsStrings.sharhLibraryTitle(isArabic),
                subtitle: SettingsStrings.sharhLibrarySubtitle(
                  state.downloadedCount,
                  SharhConfig.catalog.length,
                  isArabic,
                ),
                onTap: () => NavigatorHelper.pushNamed(AppRoutes.sharhManagerPage),
              );
            },
          ),
          const SizedBox(height: 12),
          SettingsCategoryCard(
            icon: Icons.verified_user_outlined,
            iconColor: colors.secondary,
            title: GradingMethodologyStrings.entryTitle(isArabic),
            subtitle: GradingMethodologyStrings.entrySubtitle(isArabic),
            onTap: () => NavigatorHelper.pushNamed(AppRoutes.gradingMethodologyPage),
          ),
          const SizedBox(height: 12),
          SettingsCategoryCard(
            icon: Icons.cloud_sync_rounded,
            iconColor: colors.warning,
            title: BackupStrings.settingsTitle(isArabic),
            subtitle: BackupStrings.settingsSubtitle(isArabic),
            onTap: () => BackupRestoreSheet.show(context),
          ),
        ],
      ),
    );
  }
}
