import '../../../../core/core.dart';
import '../../../features.dart';

abstract class IHadithBookDataSource {
  Future<HadithBookEntity> getHadithBook(HadithBooksEnum hadithBookEnum);
  Future<List<HadithBookEntity>> getAllHadithBook();
  Future<List<Auther>> getAllAuthers();
  Future<Auther> getAutherById(int autherId);
  int getLastReadedHadithId(HadithBooksEnum hadithBookEnum);
}

class HadithBookDataSource extends IHadithBookDataSource {
  final IJsonService _jsonService;
  final ILocalStorage _localStorage;
  final ISearchDatabaseManager _databaseManager;

  HadithBookDataSource(this._jsonService, this._localStorage, this._databaseManager);

  final Map<int, HadithBookEntity> _bookCache = {};
  final List<Auther> _authers = [];

  static const int _hadithChunkSize = 1500;

  @override
  Future<HadithBookEntity> getHadithBook(HadithBooksEnum hadithBookEnum) async {
    final cached = _bookCache[hadithBookEnum.bookId];
    if (cached != null) return cached.clone();

    final start = PrinterHelper.printStartTimer('loadBookSql_${hadithBookEnum.name}');
    final db = await _databaseManager.database;

    // Sequential queries prevent sqflite single-connection lock contention
    final bookRows = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [hadithBookEnum.bookId],
      limit: 1,
    );

    final chapterRows = await db.query(
      'chapters',
      where: 'book_id = ?',
      whereArgs: [hadithBookEnum.bookId],
      orderBy: 'id ASC',
    );

    final hadiths = <HadithEntity>[];
    int offset = 0;
    while (true) {
      final chunk = await db.query(
        'hadiths',
        columns: ['hadith_id', 'chapter_id', 'book_id', 'arabic', 'english_narrator', 'english_text'],
        where: 'book_id = ?',
        whereArgs: [hadithBookEnum.bookId],
        orderBy: 'hadith_id ASC',
        limit: _hadithChunkSize,
        offset: offset,
      );

      for (final row in chunk) {
        hadiths.add(
          HadithEntity(
            id: (row['hadith_id'] as num?)?.toInt() ?? 0,
            chapterId: (row['chapter_id'] as num?)?.toInt() ?? 0,
            bookId: (row['book_id'] as num?)?.toInt() ?? hadithBookEnum.bookId,
            arabic: (row['arabic'] as String?) ?? '',
            english: HadithEnglishInfo(
              narrator: (row['english_narrator'] as String?) ?? '',
              text: (row['english_text'] as String?) ?? '',
            ),
          ),
        );
      }

      if (chunk.length < _hadithChunkSize) break;
      offset += chunk.length;
    }

    final bookRow = bookRows.isNotEmpty ? bookRows.first : null;
    final metadata = MetadataEntity(
      autherId: (bookRow?['auther_id'] as num?)?.toInt() ?? 0,
      length: (bookRow?['length'] as num?)?.toInt() ?? hadiths.length,
      name: (bookRow?['name'] as String?) ?? hadithBookEnum.name,
      description: (bookRow?['description'] as String?) ?? '',
    );

    final chapters = [
      for (final row in chapterRows)
        ChapterEntity(
          id: (row['id'] as num?)?.toInt() ?? 0,
          bookId: (row['book_id'] as num?)?.toInt() ?? hadithBookEnum.bookId,
          arabic: (row['arabic'] as String?) ?? '',
          english: (row['english'] as String?) ?? '',
        ),
    ];

    final book = HadithBookEntity(
      id: hadithBookEnum.bookId,
      metadata: metadata,
      chapters: chapters,
      hadiths: hadiths,
    );

    _bookCache[hadithBookEnum.bookId] = book;
    PrinterHelper.printEndTimer('loadBookSql_${hadithBookEnum.name}', start);
    return book.clone();
  }

  @override
  Future<List<HadithBookEntity>> getAllHadithBook() async {
    if (_bookCache.length == HadithBooksEnum.values.length) {
      return _bookCache.values.map((b) => b.clone()).toList();
    }

    await _initHadithBooks();
    return _bookCache.values.map((b) => b.clone()).toList();
  }

  Future<void> _initHadithBooks() async {
    final start = PrinterHelper.printStartTimer('getAllHadithBook');
    for (final bookEnum in HadithBooksEnum.values) {
      if (!_bookCache.containsKey(bookEnum.bookId)) {
        await getHadithBook(bookEnum);
      }
    }
    PrinterHelper.printEndTimer('getAllHadithBook', start);
  }

  @override
  Future<List<Auther>> getAllAuthers() async {
    if (_authers.isNotEmpty) return _authers;

    final start = PrinterHelper.printStartTimer('getAllAuthers');
    final data = (await _jsonService.readJson(AppJsonPaths.authers)) as List<dynamic>;
    for (final element in data) {
      _authers.add(Auther.fromJson(element));
    }
    PrinterHelper.printEndTimer('getAllAuthers', start);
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
    return _localStorage.read<int>(AppStorageKeys.lastReadedHadithItemId(hadithBookEnum)) ?? 1;
  }
}
