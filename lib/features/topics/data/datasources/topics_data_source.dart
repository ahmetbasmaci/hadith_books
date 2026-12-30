import '../../../hadith_home/domain/entities/hadith_book_entity.dart';
import '../../../search/data/datasources/search_database_manager.dart';
import '../../domain/entities/topic_entity.dart';

abstract class ITopicsDataSource {
  Future<List<TopicEntity>> getTopics();
  Future<TopicEntity?> getTopicById(int topicId);
  Future<List<TopicHadithEntry>> getTopicHadiths(
    int topicId, {
    int limit = 20,
    int offset = 0,
  });
}

class TopicsDataSource implements ITopicsDataSource {
  final ISearchDatabaseManager _databaseManager;

  TopicsDataSource(this._databaseManager);

  @override
  Future<List<TopicEntity>> getTopics() async {
    final db = await _databaseManager.database;
    final rows = await db.rawQuery(
      '''
      SELECT t.id, t.slug, t.icon, t.title_ar, t.title_en, t.subtitle_ar, t.subtitle_en, t.sort_order,
             COUNT(ht.hadith_id) AS hadith_count
      FROM topics t
      LEFT JOIN hadith_topics ht ON ht.topic_id = t.id
      GROUP BY t.id
      ORDER BY t.sort_order ASC
      ''',
    );
    return rows.map(TopicEntity.fromDbRow).toList(growable: false);
  }

  @override
  Future<TopicEntity?> getTopicById(int topicId) async {
    final db = await _databaseManager.database;
    final rows = await db.rawQuery(
      '''
      SELECT t.id, t.slug, t.icon, t.title_ar, t.title_en, t.subtitle_ar, t.subtitle_en, t.sort_order,
             COUNT(ht.hadith_id) AS hadith_count
      FROM topics t
      LEFT JOIN hadith_topics ht ON ht.topic_id = t.id
      WHERE t.id = ?
      GROUP BY t.id
      LIMIT 1
      ''',
      [topicId],
    );
    if (rows.isEmpty) return null;
    return TopicEntity.fromDbRow(rows.first);
  }

  @override
  Future<List<TopicHadithEntry>> getTopicHadiths(
    int topicId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final db = await _databaseManager.database;
    final rows = await db.rawQuery(
      '''
      SELECT h.hadith_id, h.chapter_id, h.book_id, h.arabic, h.english_narrator, h.english_text,
             h.grade_code, h.scholar_code, h.grade_category,
             COALESCE(bb.arabic, '') AS bab_arabic,
             COALESCE(bb.english, '') AS bab_english,
             b.name AS book_name, b.name_ar AS book_name_ar, b.name_en AS book_name_en,
             b.auther_id, b.length AS book_length,
             COALESCE(c.arabic, '') AS chapter_arabic,
             COALESCE(c.english, '') AS chapter_english
      FROM hadith_topics ht
      JOIN hadiths h ON h.book_id = ht.book_id AND h.hadith_id = ht.hadith_id
      JOIN books b ON b.id = h.book_id
      LEFT JOIN babs bb ON bb.id = h.bab_id
      LEFT JOIN chapters c ON c.book_id = h.book_id AND c.id = h.chapter_id
      WHERE ht.topic_id = ?
      ORDER BY ht.rank_score DESC, ht.book_id ASC, ht.hadith_id ASC
      LIMIT ? OFFSET ?
      ''',
      [topicId, limit, offset],
    );

    return rows.map((row) {
      final bookId = (row['book_id'] as num?)?.toInt() ?? 0;
      final chapterId = (row['chapter_id'] as num?)?.toInt() ?? 0;
      final hadith = HadithEntity(
        id: (row['hadith_id'] as num?)?.toInt() ?? 0,
        chapterId: chapterId,
        bookId: bookId,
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
      final bookShell = HadithBookEntity(
        id: bookId,
        metadata: MetadataEntity(
          autherId: (row['auther_id'] as num?)?.toInt() ?? 0,
          length: (row['book_length'] as num?)?.toInt() ?? 0,
          name: (row['book_name'] as String?) ?? '',
          description: '',
          nameAr: (row['book_name_ar'] as String?) ?? '',
          nameEn: (row['book_name_en'] as String?) ?? '',
        ),
        chapters: [
          ChapterEntity(
            id: chapterId,
            bookId: bookId,
            arabic: (row['chapter_arabic'] as String?) ?? '',
            english: (row['chapter_english'] as String?) ?? '',
          ),
        ],
        hadiths: [hadith],
      );
      return TopicHadithEntry(hadith: hadith, bookShell: bookShell);
    }).toList(growable: false);
  }
}
