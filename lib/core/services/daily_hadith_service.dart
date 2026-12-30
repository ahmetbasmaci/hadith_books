import 'dart:async';

import '../enums/hadith_books_enum.dart';
import '../../features/hadith_home/data/datasources/hadith_book_data_source.dart';
import '../../features/hadith_home/domain/entities/hadith_book_entity.dart';
import 'hadith_grade_service.dart';

class DailyHadithEntry {
  final HadithBooksEnum bookEnum;
  final HadithBookEntity bookEntity;
  final HadithEntity hadith;
  final HadithGrade? grade;

  const DailyHadithEntry({
    required this.bookEnum,
    required this.bookEntity,
    required this.hadith,
    this.grade,
  });
}

abstract class IDailyHadithService {
  Future<DailyHadithEntry?> getTodayHadith({int dayOffset = 0, int cycleOffset = 0});
}

/// Deterministic curated daily hadith selector powered by a single SQLite row query
/// (ZERO full-book loading, < 0.5 ms, ~0 RAM overhead).
class DailyHadithService implements IDailyHadithService {
  final IHadithBookDataSource _bookDataSource;
  final IHadithGradeService _gradeService;

  DailyHadithService(this._bookDataSource, this._gradeService);

  static const List<HadithBooksEnum> _curatedPool = [
    HadithBooksEnum.nawawi40,
    HadithBooksEnum.riyadAssalihin,
    HadithBooksEnum.qudsi40,
    HadithBooksEnum.bukhari,
    HadithBooksEnum.muslim,
  ];

  static int _dayOfYear(DateTime dt) {
    final start = DateTime(dt.year, 1, 1);
    return dt.difference(start).inDays + 1;
  }

  @override
  Future<DailyHadithEntry?> getTodayHadith({int dayOffset = 0, int cycleOffset = 0}) async {
    final targetDate = DateTime.now().add(Duration(days: dayOffset));
    final daySeed = targetDate.year * 1000 + _dayOfYear(targetDate) + cycleOffset;
    final bookEnum = _curatedPool[daySeed % _curatedPool.length];

    final row = await _bookDataSource.getDailyHadithRow(
      bookEnum: bookEnum,
      seed: daySeed,
    );
    if (row == null) return null;

    final grade = _gradeService.getGrade(
      row.hadith.bookId,
      row.hadith.id,
      arabicText: row.hadith.arabic,
      gradeCode: row.hadith.gradeCode,
      scholarCode: row.hadith.scholarCode,
    );

    return DailyHadithEntry(
      bookEnum: row.bookEnum,
      bookEntity: row.bookShell,
      hadith: row.hadith,
      grade: grade,
    );
  }
}
