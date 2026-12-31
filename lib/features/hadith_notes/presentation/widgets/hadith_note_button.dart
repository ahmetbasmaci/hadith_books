import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../cubit/hadith_notes_cubit.dart';
import 'hadith_note_bottom_sheet.dart';

class HadithNoteButton extends StatelessWidget {
  const HadithNoteButton({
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
        final hasNote = state.noteFor(bookId, hadithId) != null;
        final neutral = colors.onBackground.withValues(alpha: 0.68);
        return Tooltip(
          message: FavoritesNotesStrings.noteButtonTooltip(isArabic),
          child: AnimatedIconParent(
            color: hasNote ? colors.primary : neutral,
            isActive: hasNote,
            onPressed: () => HadithNoteBottomSheet.show(
              context,
              bookId: bookId,
              hadithId: hadithId,
            ),
            child: hasNote
                ? AppIcons.noteFilledIcon(
                    key: ValueKey('note_filled_${bookId}_$hadithId'),
                    color: colors.primary,
                  )
                : AppIcons.noteIcon(
                    key: ValueKey('note_empty_${bookId}_$hadithId'),
                    color: neutral,
                  ),
          ),
        );
      },
    );
  }
}
