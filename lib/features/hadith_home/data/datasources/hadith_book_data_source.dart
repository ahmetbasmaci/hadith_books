import 'dart:collection';

import '../../../../core/core.dart';
import '../../../features.dart';

typedef DailyHadithDbRow = ({
  HadithBooksEnum bookEnum,
  HadithBookEntity bookShell,
  HadithEntity hadith,
});

abstract class IHadithBookDataSource {
  Future<HadithBookEntity> getHadithBook(HadithBooksEnum hadithBookEnum);
  Future<List<HadithBookEntity>> getAllHadithBook();
  Future<List<Auther>> getAllAuthers();
  Future<Auther> getAutherById(int autherId);
  int getLastReadedHadithId(HadithBooksEnum hadithBookEnum);

  // Fast SQLite-only lightweight queries (zero full-book RAM loading)
  Future<HadithBookFullModel> getBookOverview(HadithBooksEnum bookEnum);
  Future<HadithEntity?> getSingleHadith(int bookId, int hadithId);
  Future<Map<String, ({HadithBookEntity bookShell, HadithEntity hadith})>> getHadithsByKeys(
    List<(int bookId, int hadithId)> keys,
  );
  Future<DailyHadithDbRow?> getDailyHadithRow({
    required HadithBooksEnum bookEnum,
    required int seed,
  });
}

/// 100% SQLite-backed content data source with a bounded 2-book LRU cache
/// and zero deep cloning or JSON parsing.
class HadithBookDataSource extends IHadithBookDataSource {
  final ILocalStorage _localStorage;
  final ISearchDatabaseManager _databaseManager;

  HadithBookDataSource(this._localStorage, this._databaseManager);

  static const int _maxCachedBooks = 2;
  static const int _hadithChunkSize = 1500;

  final LinkedHashMap<int, HadithBookEntity> _lruBookCache = LinkedHashMap();
  final Map<int, MetadataEntity> _metadataCache = {};
  final List<Auther> _authers = [];

  void _putInLru(int bookId, HadithBookEntity entity) {
    _lruBookCache.remove(bookId);
    _lruBookCache[bookId] = entity;
    while (_lruBookCache.length > _maxCachedBooks) {
      _lruBookCache.remove(_lruBookCache.keys.first);
    }
  }

  MetadataEntity _metadataFromRow(Map<String, dynamic>? row, HadithBooksEnum bookEnum, int fallbackLen) {
    return MetadataEntity(
      autherId: (row?['auther_id'] as num?)?.toInt() ?? 0,
      length: (row?['length'] as num?)?.toInt() ?? fallbackLen,
      name: (row?['name'] as String?) ?? bookEnum.name,
      description: '',
      nameAr: (row?['name_ar'] as String?) ?? '',
      nameEn: (row?['name_en'] as String?) ?? '',
      descriptionAr: (row?['description_ar'] as String?) ?? '',
      descriptionEn: (row?['description_en'] as String?) ?? '',
    );
  }

  HadithEntity _hadithFromRow(Map<String, dynamic> row, int fallbackBookId) {
    return HadithEntity(
      id: (row['hadith_id'] as num?)?.toInt() ?? 0,
      chapterId: (row['chapter_id'] as num?)?.toInt() ?? 0,
      bookId: (row['book_id'] as num?)?.toInt() ?? fallbackBookId,
      arabic: (row['arabic'] as String?) ?? '',
      english: HadithEnglishInfo(
        narrator: (row['english_narrator'] as String?) ?? '',
        text: (row['english_text'] as String?) ?? '',
      ),
      babArabic: (row['bab_arabic'] as String?) ?? '',
      babEnglish: (row['bab_english'] as String?) ?? '',
      gradeCode: row['grade_code'] as String?,
      scholarCode: row['scholar_code'] as String?,
      gradeCategory: (row['grade_category'] as num?)?.toInt() ?? 0,
    );
  }

  ChapterEntity _chapterFromRow(Map<String, dynamic> row, int fallbackBookId) {
    return ChapterEntity(
      id: (row['id'] as num?)?.toInt() ?? 0,
      bookId: (row['book_id'] as num?)?.toInt() ?? fallbackBookId,
      arabic: (row['arabic'] as String?) ?? '',
      english: (row['english'] as String?) ?? '',
      hadithCount: (row['hadith_count'] as num?)?.toInt() ?? 0,
      firstHadithId: (row['first_hadith_id'] as num?)?.toInt() ?? 0,
      lastHadithId: (row['last_hadith_id'] as num?)?.toInt() ?? 0,
    );
  }

  Future<MetadataEntity> _getBookMetadata(HadithBooksEnum bookEnum) async {
    final cached = _metadataCache[bookEnum.bookId];
    if (cached != null) return cached;
    final db = await _databaseManager.database;
    final rows = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [bookEnum.bookId],
      limit: 1,
    );
    final meta = _metadataFromRow(rows.isNotEmpty ? rows.first : null, bookEnum, bookEnum.hadithsCount);
    _metadataCache[bookEnum.bookId] = meta;
    return meta;
  }

  @override
  Future<HadithBookEntity> getHadithBook(HadithBooksEnum hadithBookEnum) async {
    final cached = _lruBookCache.remove(hadithBookEnum.bookId);
    if (cached != null) {
      _lruBookCache[hadithBookEnum.bookId] = cached;
      return cached;
    }

    final start = PrinterHelper.printStartTimer('loadBookSql_${hadithBookEnum.name}');
    final db = await _databaseManager.database;
    final metadata = await _getBookMetadata(hadithBookEnum);

    final chapterRows = await db.query(
      'chapters',
      where: 'book_id = ?',
      whereArgs: [hadithBookEnum.bookId],
      orderBy: 'id ASC',
    );

    final hadiths = <HadithEntity>[];
    int offset = 0;
    while (true) {
      final chunk = await db.rawQuery(
        '''
        SELECT h.hadith_id, h.chapter_id, h.book_id, h.arabic, h.english_narrator, h.english_text,
               h.grade_code, h.scholar_code, h.grade_category,
               COALESCE(b.arabic, '') AS bab_arabic,
               COALESCE(b.english, '') AS bab_english
        FROM hadiths h
        LEFT JOIN babs b ON b.id = h.bab_id
        WHERE h.book_id = ?
        ORDER BY h.hadith_id ASC
        LIMIT ? OFFSET ?
        ''',
        [hadithBookEnum.bookId, _hadithChunkSize, offset],
      );

      for (final row in chunk) {
        hadiths.add(_hadithFromRow(row, hadithBookEnum.bookId));
      }
      if (chunk.length < _hadithChunkSize) break;
      offset += chunk.length;
    }

    final chapters = List<ChapterEntity>.unmodifiable(
      [for (final row in chapterRows) _chapterFromRow(row, hadithBookEnum.bookId)],
    );

    final book = HadithBookEntity(
      id: hadithBookEnum.bookId,
      metadata: metadata,
      chapters: chapters,
      hadiths: List<HadithEntity>.unmodifiable(hadiths),
    );

    _putInLru(hadithBookEnum.bookId, book);
    PrinterHelper.printEndTimer('loadBookSql_${hadithBookEnum.name}', start);
    return book;
  }

  @override
  Future<List<HadithBookEntity>> getAllHadithBook() async {
    final result = <HadithBookEntity>[];
    for (final bookEnum in HadithBooksEnum.values) {
      result.add(await getHadithBook(bookEnum));
    }
    return result;
  }

  @override
  Future<HadithBookFullModel> getBookOverview(HadithBooksEnum bookEnum) async {
    final db = await _databaseManager.database;
    final metadata = await _getBookMetadata(bookEnum);
    final chapterRows = await db.query(
      'chapters',
      where: 'book_id = ?',
      whereArgs: [bookEnum.bookId],
      orderBy: 'id ASC',
    );
    final chapters = List<ChapterEntity>.unmodifiable(
      [for (final row in chapterRows) _chapterFromRow(row, bookEnum.bookId)],
    );
    final auther = await getAutherById(metadata.autherId);
    return HadithBookFullModel(
      auther: auther,
      hadithBook: HadithBookEntity(
        id: bookEnum.bookId,
        metadata: metadata,
        chapters: chapters,
        hadiths: const [],
      ),
    );
  }

  @override
  Future<HadithEntity?> getSingleHadith(int bookId, int hadithId) async {
    final db = await _databaseManager.database;
    final rows = await db.rawQuery(
      '''
      SELECT h.hadith_id, h.chapter_id, h.book_id, h.arabic, h.english_narrator, h.english_text,
             h.grade_code, h.scholar_code, h.grade_category,
             COALESCE(b.arabic, '') AS bab_arabic,
             COALESCE(b.english, '') AS bab_english
      FROM hadiths h
      LEFT JOIN babs b ON b.id = h.bab_id
      WHERE h.book_id = ? AND h.hadith_id = ?
      LIMIT 1
      ''',
      [bookId, hadithId],
    );
    if (rows.isEmpty) return null;
    return _hadithFromRow(rows.first, bookId);
  }

  @override
  Future<Map<String, ({HadithBookEntity bookShell, HadithEntity hadith})>> getHadithsByKeys(
    List<(int bookId, int hadithId)> keys,
  ) async {
    if (keys.isEmpty) return const {};
    final db = await _databaseManager.database;
    final clauses = <String>[];
    final args = <Object?>[];
    final bookIds = <int>{};

    for (final (bId, hId) in keys) {
      clauses.add('(h.book_id = ? AND h.hadith_id = ?)');
      args.add(bId);
      args.add(hId);
      bookIds.add(bId);
    }

    final rows = await db.rawQuery(
      '''
      SELECT h.hadith_id, h.chapter_id, h.book_id, h.arabic, h.english_narrator, h.english_text,
             h.grade_code, h.scholar_code, h.grade_category,
             COALESCE(b.arabic, '') AS bab_arabic,
             COALESCE(b.english, '') AS bab_english,
             COALESCE(c.arabic, '') AS chapter_arabic,
             COALESCE(c.english, '') AS chapter_english
      FROM hadiths h
      LEFT JOIN babs b ON b.id = h.bab_id
      LEFT JOIN chapters c ON c.book_id = h.book_id AND c.id = h.chapter_id
      WHERE ${clauses.join(' OR ')}
      ''',
      args,
    );

    final shells = <int, HadithBookEntity>{};
    for (final bId in bookIds) {
      final bEnum = HadithBooksEnum.fromBookId(bId);
      if (bEnum == null) continue;
      final meta = await _getBookMetadata(bEnum);
      shells[bId] = HadithBookEntity(
        id: bId,
        metadata: meta,
        chapters: [],
        hadiths: const [],
      );
    }

    final result = <String, ({HadithBookEntity bookShell, HadithEntity hadith})>{};
    for (final row in rows) {
      final hadith = _hadithFromRow(row, 0);
      final shell = shells[hadith.bookId];
      if (shell == null) continue;
      final chId = hadith.chapterId;
      if (!shell.chapters.any((c) => c.id == chId)) {
        shell.chapters.add(
          ChapterEntity(
            id: chId,
            bookId: hadith.bookId,
            arabic: (row['chapter_arabic'] as String?) ?? '',
            english: (row['chapter_english'] as String?) ?? '',
          ),
        );
      }
      result['${hadith.bookId}_${hadith.id}'] = (bookShell: shell, hadith: hadith);
    }
    return result;
  }

  @override
  Future<DailyHadithDbRow?> getDailyHadithRow({
    required HadithBooksEnum bookEnum,
    required int seed,
  }) async {
    final db = await _databaseManager.database;
    final countRows = await db.rawQuery(
      '''
      SELECT COUNT(*) AS cnt
      FROM hadiths
      WHERE book_id = ? AND LENGTH(arabic) BETWEEN 60 AND 560 AND grade_category IN (1, 2)
      ''',
      [bookEnum.bookId],
    );
    var total = (countRows.isNotEmpty ? (countRows.first['cnt'] as num?)?.toInt() : 0) ?? 0;
    String whereClause = 'h.book_id = ? AND LENGTH(h.arabic) BETWEEN 60 AND 560 AND h.grade_category IN (1, 2)';
    if (total == 0) {
      final fallbackRows = await db.rawQuery('SELECT COUNT(*) AS cnt FROM hadiths WHERE book_id = ?', [bookEnum.bookId]);
      total = (fallbackRows.isNotEmpty ? (fallbackRows.first['cnt'] as num?)?.toInt() : 0) ?? 0;
      whereClause = 'h.book_id = ?';
    }
    if (total == 0) return null;

    final offset = ((seed * 31).abs()) % total;
    final rows = await db.rawQuery(
      '''
      SELECT h.hadith_id, h.chapter_id, h.book_id, h.arabic, h.english_narrator, h.english_text,
             h.grade_code, h.scholar_code, h.grade_category,
             COALESCE(b.arabic, '') AS bab_arabic,
             COALESCE(b.english, '') AS bab_english,
             COALESCE(c.arabic, '') AS chapter_arabic,
             COALESCE(c.english, '') AS chapter_english
      FROM hadiths h
      LEFT JOIN babs b ON b.id = h.bab_id
      LEFT JOIN chapters c ON c.book_id = h.book_id AND c.id = h.chapter_id
      WHERE $whereClause
      ORDER BY h.hadith_id ASC
      LIMIT 1 OFFSET ?
      ''',
      [bookEnum.bookId, offset],
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    final hadith = _hadithFromRow(row, bookEnum.bookId);
    final meta = await _getBookMetadata(bookEnum);
    final bookShell = HadithBookEntity(
      id: bookEnum.bookId,
      metadata: meta,
      chapters: [
        ChapterEntity(
          id: hadith.chapterId,
          bookId: bookEnum.bookId,
          arabic: (row['chapter_arabic'] as String?) ?? '',
          english: (row['chapter_english'] as String?) ?? '',
        ),
      ],
      hadiths: [hadith],
    );

    return (bookEnum: bookEnum, bookShell: bookShell, hadith: hadith);
  }

  @override
  Future<List<Auther>> getAllAuthers() async {
    if (_authers.isNotEmpty) return _authers;

    final start = PrinterHelper.printStartTimer('getAllAuthersSql');
    final db = await _databaseManager.database;
    final rows = await db.query('authors', orderBy: 'id ASC');
    for (final row in rows) {
      _authers.add(Auther.fromDbRow(row));
    }
    PrinterHelper.printEndTimer('getAllAuthersSql', start);
    return _authers;
  }

  @override
  Future<Auther> getAutherById(int autherId) async {
    if (_authers.isEmpty) {
      await getAllAuthers();
    }
    return _authers.firstWhere((element) => element.id == autherId, orElse: Auther.empty);
  }

  @override
  int getLastReadedHadithId(HadithBooksEnum hadithBookEnum) {
    return _localStorage.read<int>(AppStorageKeys.lastReadedHadithItemId(hadithBookEnum)) ?? 0;
  }
}
