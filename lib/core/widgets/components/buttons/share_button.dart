import 'package:flutter/material.dart';

import '../../../../features/hadith_home/domain/entities/hadith_book_entity.dart';
import '../../../../features/share_card/presentation/widgets/hadith_share_card_sheet.dart';
import '../../../core.dart';

class ShareButton extends StatelessWidget {
  final String content;
  final VoidCallback? onDone;
  final Widget? child;
  final HadithEntity? hadith;
  final HadithBookEntity? hadithBookEntity;

  const ShareButton({
    super.key,
    required this.content,
    this.onDone,
    this.child,
    this.hadith,
    this.hadithBookEntity,
  });

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        final neutral = context.themeColors.onBackground.withValues(alpha: 0.68);
        return AnimatedIconParent(
          color: neutral,
          child: child ?? AppIcons.shareIcon(color: neutral),
          onPressed: () async {
            if (hadith != null && hadithBookEntity != null) {
              await _showShareOptions(context);
            } else {
              await ShareHelper.shareText(context, content);
            }
            onDone?.call();
            setState(() {});
          },
        );
      },
    );
  }

  Future<void> _showShareOptions(BuildContext context) async {
    final isArabic = context.isArabicLang;
    final colors = context.themeColors;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: colors.natural.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    ShareCardStrings.shareSheetTitle(isArabic),
                    style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                  ),
                ),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primary.withValues(alpha: 0.1),
                  child: Icon(Icons.image_outlined, color: colors.primary),
                ),
                title: Text(
                  ShareCardStrings.shareAsCard(isArabic),
                  style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                ),
                subtitle: Text(
                  ShareCardStrings.shareAsCardSubtitle(isArabic),
                  style: AppStyles.xSmall.copyWith(color: colors.natural),
                ),
                onTap: () => Navigator.of(ctx).pop('card'),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primary.withValues(alpha: 0.1),
                  child: Icon(Icons.notes_rounded, color: colors.primary),
                ),
                title: Text(
                  ShareCardStrings.shareAsText(isArabic),
                  style: AppStyles.small.bold.copyWith(color: colors.onBackground),
                ),
                subtitle: Text(
                  ShareCardStrings.shareAsTextSubtitle(isArabic),
                  style: AppStyles.xSmall.copyWith(color: colors.natural),
                ),
                onTap: () => Navigator.of(ctx).pop('text'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!context.mounted || choice == null) return;
    if (choice == 'card') {
      await HadithShareCardSheet.show(
        context,
        hadith: hadith!,
        bookEntity: hadithBookEntity!,
      );
    } else if (choice == 'text') {
      await ShareHelper.shareText(context, content);
    }
  }
}
