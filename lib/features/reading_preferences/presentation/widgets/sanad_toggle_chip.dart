import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

/// Compact one-tap chip to toggle hiding/showing the chain of narration (السند).
class SanadToggleChip extends StatelessWidget {
  const SanadToggleChip({super.key, this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final isDark = context.isDark;

    return BlocBuilder<ReadingPreferencesCubit, ReadingPreferencesState>(
      builder: (context, state) {
        final active = state.hideSanad;
        final bg = active
            ? colors.primary.withValues(alpha: isDark ? 0.25 : 0.14)
            : colors.natural.withValues(alpha: isDark ? 0.18 : 0.08);
        final fg = active ? colors.primary : colors.natural;

        return InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => context.read<ReadingPreferencesCubit>().toggleHideSanad(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: compact ? 5 : 6,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: active
                    ? colors.primary.withValues(alpha: 0.5)
                    : colors.natural.withValues(alpha: 0.25),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  active ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  size: compact ? 14 : 16,
                  color: fg,
                ),
                const SizedBox(width: 4),
                Text(
                  active ? ReadingStrings.showSanad(isArabic) : ReadingStrings.hideSanad(isArabic),
                  style: AppStyles.xSmall.bold.copyWith(color: fg, height: 1.2),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
