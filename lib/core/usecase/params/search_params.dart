import 'package:equatable/equatable.dart';

import '../../core.dart';

class SearchParams extends Equatable {
  final List<HadithBooksEnum> hadithBookEnums;
  final String sentence;
  final String langCode;
  final int? chapterId;
  final Set<String>? allowedHadithKeys;
  final int limit;
  final int offset;
  final bool includeSynonyms;

  const SearchParams({
    required this.hadithBookEnums,
    required this.sentence,
    required this.langCode,
    this.chapterId,
    this.allowedHadithKeys,
    this.limit = 20,
    this.offset = 0,
    this.includeSynonyms = true,
  });

  @override
  List<Object?> get props => [
        hadithBookEnums,
        sentence,
        langCode,
        chapterId,
        allowedHadithKeys,
        limit,
        offset,
        includeSynonyms,
      ];
}
