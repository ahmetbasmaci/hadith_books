import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/features/features.dart';

/// Reading Options button shown exclusively on the Hadith reading page.
/// Opens a smooth live-updating Bottom Sheet for Font Size, Font Family, and Reading Preferences.
class HadithViewPopupButton extends StatelessWidget {
  const HadithViewPopupButton({
    super.key,
    required this.showFontSizeOption,
    this.shoHadithViewTypeOption = false,
    this.bookId,
  });

  final bool showFontSizeOption;
  final bool shoHadithViewTypeOption;
  final int? bookId;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;

    return IconButton(
      tooltip: ReadingStrings.readingOptionsTitle(isArabic),
      icon: Icon(Icons.more_vert_rounded, color: colors.onBackground),
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      onPressed: () {
        HapticFeedback.selectionClick();
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: colors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => _ReadingOptionsSheet(
            showFontSizeOption: showFontSizeOption,
          ),
        );
      },
    );
  }
}

class _ReadingOptionsSheet extends StatelessWidget {
  const _ReadingOptionsSheet({
    required this.showFontSizeOption,
  });

  final bool showFontSizeOption;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: colors.natural.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.tune_rounded, size: 20, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ReadingStrings.readingOptionsTitle(isArabic),
                  style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close_rounded, color: colors.natural, size: 20),
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 1. Font Size Control (A- / Slider / A+)
          if (showFontSizeOption) ...[
            _sectionLabel(context, ReadingStrings.fontSizeLabel(isArabic)),
            const SizedBox(height: 6),
            BlocBuilder<ChangeFontSizeSliderCubit, ChangeFontSizeSliderState>(
              builder: (context, fontState) {
                final size = fontState.fontSize.clamp(AppSizes.minFontSize, AppSizes.maxFontSize);
                final cubit = context.read<ChangeFontSizeSliderCubit>();
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.natural.withValues(alpha: isDark ? 0.2 : 0.14)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: size <= AppSizes.minFontSize
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                cubit.updateFontSize(
                                  (size - 2).clamp(AppSizes.minFontSize, AppSizes.maxFontSize),
                                );
                              },
                        icon: const Icon(Icons.text_decrease_rounded, size: 20),
                        color: colors.primary,
                        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                      Expanded(
                        child: Slider(
                          value: size,
                          min: AppSizes.minFontSize,
                          max: AppSizes.maxFontSize,
                          divisions: ((AppSizes.maxFontSize - AppSizes.minFontSize) / 1).round(),
                          activeColor: colors.primary,
                          inactiveColor: colors.natural.withValues(alpha: 0.25),
                          onChanged: (v) => cubit.updateFontSize(v.roundToDouble()),
                        ),
                      ),
                      IconButton(
                        onPressed: size >= AppSizes.maxFontSize
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                cubit.updateFontSize(
                                  (size + 2).clamp(AppSizes.minFontSize, AppSizes.maxFontSize),
                                );
                              },
                        icon: const Icon(Icons.text_increase_rounded, size: 20),
                        color: colors.primary,
                        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: isDark ? 0.2 : 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${size.round()}',
                          style: AppStyles.xSmall.bold.copyWith(color: colors.primary),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),

            // 2. Font Family Chips (rendered in actual classical font)
            _sectionLabel(context, ReadingStrings.fontStyleLabel(isArabic)),
            const SizedBox(height: 6),
            BlocBuilder<ChangeHadithFontStyleCubit, ChangeHadithFontStyleState>(
              builder: (context, styleState) {
                return SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: AppFontsEnum.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final font = AppFontsEnum.values[index];
                      final selected = styleState.hadithFontStyleEnum == font;
                      return Material(
                        color: selected ? colors.primary : colors.background,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            context.read<ChangeHadithFontStyleCubit>().updateFontStyle(font);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? colors.primary
                                    : colors.natural.withValues(alpha: isDark ? 0.24 : 0.18),
                              ),
                            ),
                            child: Text(
                              font.translate,
                              style: TextStyle(
                                fontFamily: font.name,
                                fontSize: 15,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? Colors.white : colors.onBackground,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
          ],

          // 3. Scholarly Reading Preference Toggles
          if (isArabic)
            BlocBuilder<ReadingPreferencesCubit, ReadingPreferencesState>(
              builder: (context, prefs) {
                final cubit = context.read<ReadingPreferencesCubit>();
                return Container(
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.natural.withValues(alpha: isDark ? 0.2 : 0.14)),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        dense: true,
                        activeTrackColor: colors.primary,
                        title: Text(
                          ReadingStrings.hideSanad(isArabic),
                          style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                        ),
                        value: prefs.hideSanad,
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          cubit.setHideSanad(v);
                        },
                      ),
                      Divider(height: 1, indent: 14, endIndent: 14, color: colors.natural.withValues(alpha: 0.14)),
                      SwitchListTile.adaptive(
                        dense: true,
                        activeTrackColor: colors.primary,
                        title: Text(
                          ReadingStrings.colorizeTextTitle(isArabic),
                          style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                        ),
                        value: prefs.colorizeHadithText,
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          cubit.setColorizeHadithText(v);
                        },
                      ),
                      Divider(height: 1, indent: 14, endIndent: 14, color: colors.natural.withValues(alpha: 0.14)),
                      SwitchListTile.adaptive(
                        dense: true,
                        activeTrackColor: colors.primary,
                        title: Text(
                          GharibStrings.toggleTitle(isArabic),
                          style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                        ),
                        value: prefs.showGharibHighlights,
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          cubit.setShowGharibHighlights(v);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Text(
      text,
      style: AppStyles.xSmall.bold.copyWith(color: context.themeColors.natural),
    );
  }
}
