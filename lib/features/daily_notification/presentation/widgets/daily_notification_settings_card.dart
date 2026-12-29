import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

class DailyNotificationSettingsCard extends StatelessWidget {
  const DailyNotificationSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    return BlocBuilder<DailyNotificationCubit, DailyNotificationState>(
      builder: (context, state) {
        final cubit = context.read<DailyNotificationCubit>();
        return Card(
          elevation: 3,
          child: Column(
            children: [
              SwitchListTile.adaptive(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.smallBorderRadius),
                    bottom: state.enabled ? Radius.zero : Radius.circular(AppSizes.smallBorderRadius),
                  ),
                ),
                activeTrackColor: colors.primary,
                secondary: Icon(Icons.notifications_active_outlined, color: colors.primary),
                title: Text(
                  DailyNotificationStrings.settingsTitle(isArabic),
                  style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                ),
                subtitle: Text(
                  DailyNotificationStrings.settingsSubtitle(isArabic),
                  style: AppStyles.xSmall.copyWith(color: colors.natural),
                ),
                value: state.enabled,
                onChanged: (value) async {
                  final ok = await cubit.setEnabled(value, isArabic: isArabic);
                  if (!context.mounted) return;
                  if (!ok) {
                    ToatsHelper.error(DailyNotificationStrings.permissionDenied(isArabic));
                  } else if (value) {
                    ToatsHelper.success(
                      DailyNotificationStrings.enabledToast(
                        state.formattedTime(isArabic),
                        isArabic,
                      ),
                    );
                  } else {
                    ToatsHelper.info(DailyNotificationStrings.disabledToast(isArabic));
                  }
                },
              ),
              if (state.enabled) ...[
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colors.natural.withValues(alpha: 0.16),
                ),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(AppSizes.smallBorderRadius),
                    ),
                  ),
                  leading: Icon(Icons.schedule_rounded, color: colors.secondary),
                  title: Text(
                    DailyNotificationStrings.timeLabel(isArabic),
                    style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: colors.secondary.withValues(alpha: context.isDark ? 0.2 : 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      state.formattedTime(isArabic),
                      style: AppStyles.xSmall.bold.copyWith(color: colors.secondary),
                    ),
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: state.time,
                    );
                    if (picked != null && context.mounted) {
                      await cubit.setTime(picked, isArabic: isArabic);
                      if (context.mounted) {
                        ToatsHelper.success(
                          DailyNotificationStrings.enabledToast(
                            cubit.state.formattedTime(isArabic),
                            isArabic,
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
