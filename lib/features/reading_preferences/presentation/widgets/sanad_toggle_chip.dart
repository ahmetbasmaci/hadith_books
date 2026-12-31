import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

/// Unified control to toggle hiding/showing the chain of narration (السند).
/// In compact mode renders a calm ghost icon matching the card action toolbar.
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
        final neutral = colors.onBackground.withValues(alpha: 0.68);
        final fg = active ? colors.primary : neutral;

        if (compact) {
          return Tooltip(
            message: ReadingStrings.sanadTooltip(active, isArabic),
            child: AnimatedIconParent(
              color: fg,
              isActive: active,
              onPressed: () {
                HapticFeedback.selectionClick();
                context.read<ReadingPreferencesCubit>().toggleHideSanad();
              },
              child: Icon(
                active ? Icons.visibility_off_rounded : Icons.visibility_outlined,
                key: ValueKey('sanad_$active'),
                size: 21,
                color: fg,
              ),
            ),
          );
        }

        final bg = active
            ? colors.primary.withValues(alpha: isDark ? 0.18 : 0.1)
            : Colors.transparent;

        return Material(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => context.read<ReadingPreferencesCubit>().toggleHideSanad(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: active
                      ? colors.primary.withValues(alpha: 0.45)
                      : colors.natural.withValues(alpha: 0.25),
                  width: 0.8,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    active ? Icons.visibility_off_rounded : Icons.visibility_outlined,
                    size: 16,
                    color: fg,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    ReadingStrings.sanadTooltip(active, isArabic),
                    style: AppStyles.xSmall.bold.copyWith(color: fg, height: 1.2),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
