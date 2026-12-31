import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';

import '../../../../../../../config/local/l10n.dart';
import '../../../../../../features.dart';

/// Smooth debounced reading slider: previews actual `hadith.id` while dragging
/// and commits `PageView.jumpToPage` on release (`onChangeEnd`) to avoid frame stutter.
class HadithViewPageSlider extends StatefulWidget {
  const HadithViewPageSlider({
    super.key,
    required this.startIndex,
    required this.length,
  });

  final double startIndex;
  final double length;

  @override
  State<HadithViewPageSlider> createState() => _HadithViewPageSliderState();
}

class _HadithViewPageSliderState extends State<HadithViewPageSlider> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final maxVal = (widget.length - 1).clamp(1.0, double.infinity);

    return BlocBuilder<HadithViewCubit, HadithViewState>(
      buildWhen: (prev, curr) {
        if (prev is HadithViewLoaded && curr is HadithViewLoaded) {
          return prev.pageIndex != curr.pageIndex;
        }
        return true;
      },
      builder: (context, state) {
        final rawValue = _dragValue ?? (state is HadithViewLoaded ? state.pageIndex.toDouble() : 0.0);
        final clampedValue = rawValue.clamp(0.0, maxVal);
        final previewIdx = clampedValue.round();

        int displayHadithId = (previewIdx + widget.startIndex).toInt();
        if (state is HadithViewLoaded) {
          final list = state.hadithBookFullModel.hadithBook.hadiths;
          if (previewIdx >= 0 && previewIdx < list.length) {
            displayHadithId = list[previewIdx].id;
          }
        }

        return SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            activeTrackColor: colors.primary,
            inactiveTrackColor: colors.natural.withValues(alpha: 0.24),
            thumbColor: colors.primary,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            overlayColor: colors.primary.withValues(alpha: 0.14),
            showValueIndicator: ShowValueIndicator.onlyForDiscrete,
          ),
          child: Slider(
            value: clampedValue,
            min: 0,
            max: maxVal,
            divisions: maxVal.toInt(),
            label: '${AppStrings.of(context).hadithNumber} $displayHadithId',
            onChanged: (double newVal) {
              setState(() => _dragValue = newVal);
            },
            onChangeEnd: (double newVal) {
              final target = newVal.round();
              setState(() => _dragValue = null);
              HapticFeedback.selectionClick();
              context.read<HadithViewCubit>().updateHadithPage(target);
            },
          ),
        );
      },
    );
  }
}
