import 'package:equatable/equatable.dart';

import '../../core.dart';

class SearchParams extends Equatable {
  final List<HadithBooksEnum> hadithBookEnums;
  final Set<int>? filterBookIds;
  final String sentence;
  final String langCode;
  final int? chapterId;
  final Set<String>? allowedHadithKeys;
  final int limit;
  final int offset;
  final bool includeSynonyms;
  final bool computeBookCounts;
  final bool onlyAuthentic;

  const SearchParams({
    required this.hadithBookEnums,
    this.filterBookIds,
    required this.sentence,
    required this.langCode,
    this.chapterId,
    this.allowedHadithKeys,
    this.limit = 20,
    this.offset = 0,
    this.includeSynonyms = true,
    this.computeBookCounts = false,
    this.onlyAuthentic = false,
  });

  @override
  List<Object?> get props => [
        hadithBookEnums,
        filterBookIds,
        sentence,
        langCode,
        chapterId,
        allowedHadithKeys,
        limit,
        offset,
        includeSynonyms,
        computeBookCounts,
        onlyAuthentic,
      ];
}
