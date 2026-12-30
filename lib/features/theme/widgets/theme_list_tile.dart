import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/local/l10n.dart';
import '../../../config/theme/app_themes.dart';
import '../../../core/core.dart';
import '../cubit/theme_cubit.dart';

/// 4-theme selector card (Light, Sepia Paper, Dark, AMOLED) with live color swatches.
class ThemeListTile extends StatelessWidget {
  const ThemeListTile({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;

    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return Card(
          elevation: 2.5,
          child: Padding(
            padding: EdgeInsets.all(AppSizes.mediumSpace + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.palette_rounded, color: colors.primary, size: 22),
                    HorizontalSpace.small(),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.of(context).theme,
                            style: AppStyles.normal.bold.copyWith(color: colors.onBackground),
                          ),
                          Text(
                            AppStrings.of(context).changeTheme,
                            style: AppStyles.xSmall.copyWith(color: colors.natural),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.65,
                  children: [
                    for (final mode in AppThemeMode.values)
                      _ThemeSwatchTile(
                        mode: mode,
                        selected: state.mode == mode,
                        isArabic: isArabic,
                        onTap: () => context.read<ThemeCubit>().updateThemeMode(mode),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ThemeSwatchTile extends StatelessWidget {
  const _ThemeSwatchTile({
    required this.mode,
    required this.selected,
    required this.isArabic,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemes.colorsFor(mode);
    final activeBorder = context.themeColors.primary;

    return Material(
      color: palette.background,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? activeBorder : context.themeColors.natural.withValues(alpha: 0.28),
              width: selected ? 2.0 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.surface,
                  border: Border.all(color: palette.primary, width: 3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  mode.label(isArabic),
                  style: AppStyles.xSmall.bold.copyWith(color: palette.onBackground),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, size: 16, color: activeBorder),
            ],
          ),
        ),
      ),
    );
  }
}
