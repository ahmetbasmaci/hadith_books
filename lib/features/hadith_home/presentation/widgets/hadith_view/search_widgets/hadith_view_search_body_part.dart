import 'package:flutter/material.dart';

import '../../../../../features.dart';

class HadithViewSearchBodyPart extends StatelessWidget {
  const HadithViewSearchBodyPart({
    super.key,
    required this.hadithBookEntities,
    required this.searchText,
    this.chapterId,
    this.allowedHadithKeys,
  });

  final String searchText;
  final List<HadithBookEntity> hadithBookEntities;
  final int? chapterId;
  final Set<String>? allowedHadithKeys;

  @override
  Widget build(BuildContext context) {
    if (searchText.trim().isEmpty) {
      if (hadithBookEntities.isEmpty) return const SizedBox();
      return HadithViweBodyAllItems(hadithBookEntities: hadithBookEntities);
    }

    return HadithViewBodySearchedItems(
      hadithBookEntities: hadithBookEntities,
      searchText: searchText,
      chapterId: chapterId,
      allowedHadithKeys: allowedHadithKeys,
    );
  }
}
