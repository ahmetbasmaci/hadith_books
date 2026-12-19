import 'package:flutter/material.dart';

import '../../../../../../core/core.dart';
import '../../../../../features.dart';

class HadithViewSearchBodyPart extends StatelessWidget {
  const HadithViewSearchBodyPart({
    super.key,
    required this.hadithBookEntities,
    required this.selectedBookEnums,
    required this.searchText,
    this.chapterId,
    this.allowedHadithKeys,
  });

  final String searchText;
  final List<HadithBookEntity> hadithBookEntities;
  final List<HadithBooksEnum> selectedBookEnums;
  final int? chapterId;
  final Set<String>? allowedHadithKeys;

  @override
  Widget build(BuildContext context) {
    if (searchText.trim().isEmpty) {
      if (hadithBookEntities.isEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.all(AppSizes.screenPadding * 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_rounded, size: 52, color: context.themeColors.natural.withValues(alpha: 0.6)),
                VerticalSpace.medium(),
                Text(
                  context.isArabicLang
                      ? 'ابحث بكلمة أو جملة أو رقم الحديث داخل الكتب المختارة'
                      : 'Search by word, phrase, or hadith number in selected books',
                  style: AppStyles.normal.copyWith(color: context.themeColors.natural),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }
      return HadithViweBodyAllItems(hadithBookEntities: hadithBookEntities);
    }

    return HadithViewBodySearchedItems(
      hadithBookEntities: hadithBookEntities,
      selectedBookEnums: selectedBookEnums,
      searchText: searchText,
      chapterId: chapterId,
      allowedHadithKeys: allowedHadithKeys,
    );
  }
}
