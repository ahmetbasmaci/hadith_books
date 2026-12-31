import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/features/features.dart';

/// Sleek 36px progress scrubber bar with swipe navigation and tappable `#hadithId / total` jump pill.
class HadithViewPageSliderContainer extends StatelessWidget {
  const HadithViewPageSliderContainer({
    super.key,
    required this.startIndex,
    required this.endIndex,
  });

  final double startIndex;
  final double endIndex;

  Future<void> _showJumpDialog(BuildContext context, int maxCount) async {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final controller = TextEditingController();
    final cubit = context.read<HadithViewCubit>();

    final target = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          ReadingStrings.jumpToHadithTitle(isArabic),
          style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            hintText: ReadingStrings.jumpToHadithHint(maxCount, isArabic),
            filled: true,
            fillColor: colors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onSubmitted: (val) => Navigator.of(ctx).pop(int.tryParse(val.trim())),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ReadingStrings.cancelLabel(isArabic)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(int.tryParse(controller.text.trim())),
            child: Text(ReadingStrings.goLabel(isArabic)),
          ),
        ],
      ),
    );
    controller.dispose();

    if (target != null && target > 0 && context.mounted) {
      cubit.jumpToHadithNumber(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final total = endIndex.toInt().clamp(1, 999999);

    return Container(
      width: context.width,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.natural.withValues(alpha: 0.14),
            width: 0.6,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: BlocBuilder<HadithViewCubit, HadithViewState>(
        buildWhen: (prev, curr) {
          if (prev is HadithViewLoaded && curr is HadithViewLoaded) {
            return prev.pageIndex != curr.pageIndex;
          }
          return true;
        },
        builder: (context, state) {
          final isLoaded = state is HadithViewLoaded;
          final currentIdx = isLoaded ? state.pageIndex : 0;

          int actualHadithId = (currentIdx + 1).clamp(1, total);
          if (isLoaded) {
            final hadiths = state.hadithBookFullModel.hadithBook.hadiths;
            if (currentIdx >= 0 && currentIdx < hadiths.length) {
              actualHadithId = hadiths[currentIdx].id;
            }
          }

          return Row(
            children: <Widget>[
              Expanded(
                child: HadithViewPageSlider(startIndex: startIndex, length: endIndex),
              ),
              const SizedBox(width: 6),
              Material(
                color: colors.background,
                borderRadius: BorderRadius.circular(999),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: isLoaded ? () => _showJumpDialog(context, total) : null,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: colors.natural.withValues(alpha: 0.2),
                        width: 0.6,
                      ),
                    ),
                    child: Text(
                      '#$actualHadithId / $total',
                      style: AppStyles.xSmall.bold.copyWith(
                        color: colors.natural,
                        fontSize: 11,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
