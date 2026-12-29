import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../cubit/hadith_notes_cubit.dart';

class HadithNoteBottomSheet extends StatefulWidget {
  const HadithNoteBottomSheet({
    super.key,
    required this.bookId,
    required this.hadithId,
    this.initialText = '',
  });

  final int bookId;
  final int hadithId;
  final String initialText;

  static Future<void> show(
    BuildContext context, {
    required int bookId,
    required int hadithId,
  }) {
    final existing = context.read<HadithNotesCubit>().state.noteFor(bookId, hadithId);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.themeColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => HadithNoteBottomSheet(
        bookId: bookId,
        hadithId: hadithId,
        initialText: existing?.noteText ?? '',
      ),
    );
  }

  @override
  State<HadithNoteBottomSheet> createState() => _HadithNoteBottomSheetState();
}

class _HadithNoteBottomSheetState extends State<HadithNoteBottomSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final hasExisting = widget.initialText.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.screenPadding,
        right: AppSizes.screenPadding,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: colors.natural.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Row(
            children: [
              Icon(Icons.edit_note_rounded, color: colors.secondary, size: 24),
              const SizedBox(width: 8),
              Text(
                hasExisting
                    ? FavoritesNotesStrings.editNoteTitle(isArabic)
                    : FavoritesNotesStrings.addNoteTitle(isArabic),
                style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
              ),
              const Spacer(),
              Text(
                HomeStrings.hadithNumberLabel(widget.hadithId, isArabic),
                style: AppStyles.xSmall.copyWith(color: colors.natural),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 4,
            maxLines: 7,
            style: AppStyles.normal.copyWith(color: colors.onBackground, height: 1.5),
            decoration: InputDecoration(
              hintText: FavoritesNotesStrings.noteHint(isArabic),
              filled: true,
              fillColor: colors.noteSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
                borderSide: BorderSide(color: colors.warning.withValues(alpha: 0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
                borderSide: BorderSide(color: colors.warning.withValues(alpha: 0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
                borderSide: BorderSide(color: colors.primary, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (hasExisting) ...[
                TextButton.icon(
                  onPressed: () async {
                    await context.read<HadithNotesCubit>().deleteNote(widget.bookId, widget.hadithId);
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      ToatsHelper.success(FavoritesNotesStrings.noteDeletedToast(isArabic));
                    }
                  },
                  icon: Icon(Icons.delete_outline_rounded, color: colors.error, size: 18),
                  label: Text(
                    FavoritesNotesStrings.delete(isArabic),
                    style: AppStyles.small.bold.copyWith(color: colors.error),
                  ),
                ),
                const Spacer(),
              ] else
                const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(FavoritesNotesStrings.cancel(isArabic)),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  await context.read<HadithNotesCubit>().saveNote(
                        widget.bookId,
                        widget.hadithId,
                        _controller.text,
                      );
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ToatsHelper.success(FavoritesNotesStrings.noteSavedToast(isArabic));
                  }
                },
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(FavoritesNotesStrings.save(isArabic)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
