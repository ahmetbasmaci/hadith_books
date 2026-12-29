import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

class DailyReadingGoalCard extends StatelessWidget {
  const DailyReadingGoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return BlocBuilder<ReadingGoalCubit, ReadingGoalState>(
      builder: (context, state) {
        final accent = state.completedToday ? colors.gradeSahih : colors.primary;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.screenPadding),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => showGoalPicker(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: accent.withValues(alpha: isDark ? 0.35 : 0.22),
                  width: 0.9,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    state.completedToday ? Icons.verified_rounded : Icons.track_changes_rounded,
                    color: accent,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              HomeStrings.dailyGoalTitle(isArabic),
                              style: AppStyles.xSmall.bold.copyWith(color: colors.onBackground),
                            ),
                            const Spacer(),
                            Text(
                              state.completedToday
                                  ? HomeStrings.dailyGoalCompleted(isArabic)
                                  : HomeStrings.dailyGoalProgress(
                                      state.todayReadCount,
                                      state.dailyTarget,
                                      isArabic,
                                    ),
                              style: AppStyles.xSmall.bold.copyWith(color: accent, fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: state.progress,
                            minHeight: 5,
                            backgroundColor: colors.natural.withValues(alpha: 0.16),
                            valueColor: AlwaysStoppedAnimation<Color>(accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (state.streakDays > 0) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: colors.warning.withValues(alpha: isDark ? 0.22 : 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.local_fire_department_rounded, size: 14, color: colors.warning),
                          const SizedBox(width: 2),
                          Text(
                            HomeStrings.streakDays(state.streakDays, isArabic),
                            style: AppStyles.xSmall.bold.copyWith(color: colors.warning, fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> showGoalPicker(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final cubit = context.read<ReadingGoalCubit>();

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                HomeStrings.dailyGoalSettingTitle(isArabic),
                style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final option in ReadingGoalCubit.targetOptions)
                    ChoiceChip(
                      label: Text(
                        HomeStrings.dailyGoalOption(option, isArabic),
                        style: AppStyles.small.bold.copyWith(
                          color: cubit.state.dailyTarget == option
                              ? colors.primary
                              : colors.onBackground,
                        ),
                      ),
                      selected: cubit.state.dailyTarget == option,
                      selectedColor: colors.primary.withValues(alpha: 0.16),
                      onSelected: (_) {
                        cubit.setDailyTarget(option);
                        Navigator.of(ctx).pop();
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
