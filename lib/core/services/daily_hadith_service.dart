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

/// Deterministic curated daily hadith selector reused across:
/// - Home Screen Daily Hadith Card
/// - Optional 14-day Daily Notification Queue
/// - Android Home Screen Widget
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
    await _gradeService.ensureLoaded();

    final targetDate = DateTime.now().add(Duration(days: dayOffset));
    final daySeed = targetDate.year * 1000 + _dayOfYear(targetDate) + cycleOffset;
    final bookEnum = _curatedPool[daySeed % _curatedPool.length];

    final book = await _bookDataSource.getHadithBook(bookEnum);
    if (book.hadiths.isEmpty) return null;

    // Prefer concise hadiths so card, notification, and widget read crisply
    final concise = book.hadiths.where((h) => h.arabic.length >= 60 && h.arabic.length <= 560).toList();
    final pool = concise.isNotEmpty ? concise : book.hadiths;
    final picked = pool[(daySeed * 31) % pool.length];
    final grade = _gradeService.getGrade(picked.bookId, picked.id, arabicText: picked.arabic);

    return DailyHadithEntry(
      bookEnum: bookEnum,
      bookEntity: book,
      hadith: picked,
      grade: grade,
    );
  }
}
