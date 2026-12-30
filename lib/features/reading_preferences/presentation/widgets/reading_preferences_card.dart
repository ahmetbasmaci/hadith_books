import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

/// Settings card for toggling Sanad visibility, text coloring, and Gharib al-Hadith tooltips.
class ReadingPreferencesCard extends StatelessWidget {
  const ReadingPreferencesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    return BlocBuilder<ReadingPreferencesCubit, ReadingPreferencesState>(
      builder: (context, state) {
        final cubit = context.read<ReadingPreferencesCubit>();
        return Card(
          elevation: 2.5,
          child: Column(
            children: [
              SwitchListTile.adaptive(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppSizes.smallBorderRadius),
                  ),
                ),
                activeTrackColor: colors.primary,
                secondary: Icon(Icons.short_text_rounded, color: colors.sanadText),
                title: Text(
                  ReadingStrings.hideSanad(isArabic),
                  style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                ),
                subtitle: Text(
                  ReadingStrings.hideSanadSubtitle(isArabic),
                  style: AppStyles.xSmall.copyWith(color: colors.natural),
                ),
                value: state.hideSanad,
                onChanged: cubit.setHideSanad,
              ),
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colors.natural.withValues(alpha: 0.16),
              ),
              SwitchListTile.adaptive(
                activeTrackColor: colors.primary,
                secondary: Icon(Icons.palette_outlined, color: colors.propheticText),
                title: Text(
                  ReadingStrings.colorizeTextTitle(isArabic),
                  style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                ),
                subtitle: Text(
                  ReadingStrings.colorizeTextSubtitle(isArabic),
                  style: AppStyles.xSmall.copyWith(color: colors.natural),
                ),
                value: state.colorizeHadithText,
                onChanged: cubit.setColorizeHadithText,
              ),
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colors.natural.withValues(alpha: 0.16),
              ),
              SwitchListTile.adaptive(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(AppSizes.smallBorderRadius),
                  ),
                ),
                activeTrackColor: colors.primary,
                secondary: Icon(Icons.menu_book_rounded, color: colors.secondary),
                title: Text(
                  GharibStrings.toggleTitle(isArabic),
                  style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                ),
                subtitle: Text(
                  GharibStrings.toggleSubtitle(isArabic),
                  style: AppStyles.xSmall.copyWith(color: colors.natural),
                ),
                value: state.showGharibHighlights,
                onChanged: cubit.setShowGharibHighlights,
              ),
            ],
          ),
        );
      },
    );
  }
}
