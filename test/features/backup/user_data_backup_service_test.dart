import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/features/backup/data/user_data_backup_service.dart';
import 'package:sqflite/sqflite.dart';

class _StubDbManager implements IDatabaseManager {
  @override
  Future<void> closeDatabase() async {}
  @override
  Future<int> deleteById({required String tableName, required int id}) async => 0;
  @override
  Future<void> deleteDB() async {}
  @override
  Future<int> deleteRowsWhere({required String tableName, required String column, required dynamic value}) async => 0;
  @override
  Future<int> deleteWhere({required String tableName, required String where, required List<Object?> whereArgs}) async => 0;
  @override
  Future<void> execute(String sql, [List<Object?>? args]) async {}
  @override
  Future<List<Map<String, dynamic>>> getAllRows({required String tableName}) async => const [];
  @override
  Future<Map<String, dynamic>> getFirstRowWhere({required String tableName, required String column, required dynamic value}) async => const {};
  @override
  Future<Map<String, dynamic>?> getRowById({required String tableName, required int hadithId, required int bookId}) async => null;
  @override
  Future<int> getRowCount({required String tableName}) async => 0;
  @override
  Future<List<Map<String, dynamic>>> getRowsWhere({required String tableName, required String column, required dynamic value}) async => const [];
  @override
  Future<int> insert({required String tableName, required Map<String, Object?> values}) async => 1;
  @override
  Future<void> onCreate(Database db, int version, String creatString) async {}
  @override
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion, String tableName, String creatString) async {}
  @override
  Future<List<Map<String, dynamic>>> rawQuery(String query) async => const [];
  @override
  Future<List<Map<String, dynamic>>> rawQueryWithArgs(String query, List<Object?> args) async => const [];
  @override
  Future<int> updateById({required String tableName, required Map<String, Object?> values, required int id}) async => 0;
  @override
  Future<int> updateWhere({required String tableName, required Map<String, Object?> values, required String where, required List<Object?> whereArgs}) async => 0;
}

void main() {
  final service = UserDataBackupService(_StubDbManager());

  test('parseAndPreview validates counts accurately', () {
    const raw = '''
    {
      "app": "hadith_encyclopedia",
      "version": 1,
      "folders": [{"id": 1, "name": "عام"}, {"id": 2, "name": "الصبر"}],
      "favorites": [{"bookId": 1, "hadithId": 1}],
      "notes": [{"bookId": 1, "hadithId": 1, "noteText": "فائدة قيمة"}, {"bookId": 2, "hadithId": 5, "noteText": "تأمل"}]
    }
    ''';
    final preview = service.parseAndPreview(raw);
    expect(preview.version, 1);
    expect(preview.foldersCount, 2);
    expect(preview.favoritesCount, 1);
    expect(preview.notesCount, 2);
  });

  test('parseAndPreview rejects invalid JSON structure', () {
    expect(() => service.parseAndPreview('[]'), throwsFormatException);
    expect(() => service.parseAndPreview('{"folders": []}'), throwsFormatException);
  });
}
