import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

/// Nested Settings sub-page for Daily Hadith Notifications & Widget refresh info.
class SettingsNotificationsPage extends StatelessWidget {
  const SettingsNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: AppSizes.xxLargeSpace),
      child: Column(
        children: [
          VerticalSpace.small(),
          const DailyNotificationSettingsCard(),
          if (!kIsWeb && Platform.isAndroid) ...[
            VerticalSpace.medium(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: isDark ? 0.28 : 0.18),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: isDark ? 0.2 : 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.widgets_outlined, color: colors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            SettingsStrings.widgetInfoTitle(isArabic),
                            style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            SettingsStrings.widgetInfoSubtitle(isArabic),
                            style: AppStyles.xSmall.copyWith(color: colors.natural, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
