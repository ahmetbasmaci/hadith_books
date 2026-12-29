import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../cubit/hadith_notes_cubit.dart';
import 'hadith_note_bottom_sheet.dart';

class InlineHadithNoteCard extends StatelessWidget {
  const InlineHadithNoteCard({
    super.key,
    required this.bookId,
    required this.hadithId,
  });

  final int bookId;
  final int hadithId;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;

    return BlocBuilder<HadithNotesCubit, HadithNotesState>(
      builder: (context, state) {
        final note = state.noteFor(bookId, hadithId);
        if (note == null) return const SizedBox.shrink();

        return Padding(
          padding: EdgeInsets.only(top: AppSizes.smallSpace + 2),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
            onTap: () => HadithNoteBottomSheet.show(
              context,
              bookId: bookId,
              hadithId: hadithId,
            ),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.mediumSpace,
                vertical: AppSizes.smallSpace + 2,
              ),
              decoration: BoxDecoration(
                color: colors.noteSurface,
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                border: Border.all(
                  color: colors.warning.withValues(alpha: context.isDark ? 0.35 : 0.3),
                  width: 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.sticky_note_2_rounded, size: 14, color: colors.warning),
                      const SizedBox(width: 6),
                      Text(
                        FavoritesNotesStrings.myNoteLabel(isArabic),
                        style: AppStyles.xSmall.bold.copyWith(color: colors.warning),
                      ),
                      const Spacer(),
                      Icon(Icons.edit_outlined, size: 14, color: colors.natural),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note.noteText,
                    style: AppStyles.small.copyWith(
                      color: colors.onBackground,
                      height: 1.5,
                    ),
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
