import '../../../../core/database/i_database_manager.dart';
import '../../../../core/database/tables/hadith_note_table.dart';
import '../../domain/entities/hadith_note_entity.dart';

abstract class IHadithNotesDataSource {
  Future<Map<String, HadithNoteEntity>> getAllNotes();
  Future<HadithNoteEntity> upsertNote(int bookId, int hadithId, String text);
  Future<void> deleteNote(int bookId, int hadithId);
}

class HadithNotesDataSource implements IHadithNotesDataSource {
  final IDatabaseManager _db;

  HadithNotesDataSource(this._db);

  @override
  Future<Map<String, HadithNoteEntity>> getAllNotes() async {
    final rows = await _db.rawQuery(
      'SELECT * FROM ${HadithNoteTable.tableName} ORDER BY ${HadithNoteTable.updatedAt} DESC',
    );
    final map = <String, HadithNoteEntity>{};
    for (final row in rows) {
      final b = (row[HadithNoteTable.bookId] as num?)?.toInt();
      final h = (row[HadithNoteTable.hadithId] as num?)?.toInt();
      final text = (row[HadithNoteTable.noteText] as String?) ?? '';
      final ts = (row[HadithNoteTable.updatedAt] as num?)?.toInt() ?? 0;
      if (b != null && h != null && text.trim().isNotEmpty) {
        final entity = HadithNoteEntity(bookId: b, hadithId: h, noteText: text, updatedAt: ts);
        map[entity.key] = entity;
      }
    }
    return map;
  }

  @override
  Future<HadithNoteEntity> upsertNote(int bookId, int hadithId, String text) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final entity = HadithNoteEntity(
      bookId: bookId,
      hadithId: hadithId,
      noteText: text.trim(),
      updatedAt: now,
    );
    await _db.insert(
      tableName: HadithNoteTable.tableName,
      values: {
        HadithNoteTable.bookId: bookId,
        HadithNoteTable.hadithId: hadithId,
        HadithNoteTable.noteText: entity.noteText,
        HadithNoteTable.updatedAt: now,
      },
    );
    return entity;
  }

  @override
  Future<void> deleteNote(int bookId, int hadithId) async {
    await _db.deleteWhere(
      tableName: HadithNoteTable.tableName,
      where: '${HadithNoteTable.bookId} = ? AND ${HadithNoteTable.hadithId} = ?',
      whereArgs: [bookId, hadithId],
    );
  }
}
