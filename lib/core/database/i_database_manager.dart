import 'package:sqflite/sqflite.dart';

abstract class IDatabaseManager {
  Future<int> insert({
    required String tableName,
    required Map<String, Object?> values,
  });

  Future<int> updateById({
    required String tableName,
    required Map<String, Object?> values,
    required int id,
  });

  Future<int> updateWhere({
    required String tableName,
    required Map<String, Object?> values,
    required String where,
    required List<Object?> whereArgs,
  });

  Future<int> deleteById({
    required String tableName,
    required int id,
  });

  Future<int> deleteWhere({
    required String tableName,
    required String where,
    required List<Object?> whereArgs,
  });

  Future<Map<String, dynamic>?> getRowById({
    required String tableName,
    required int hadithId,
    required int bookId,
  });

  Future<List<Map<String, dynamic>>> getAllRows({required String tableName});

  Future<List<Map<String, dynamic>>> getRowsWhere({
    required String tableName,
    required String column,
    required dynamic value,
  });

  Future<Map<String, dynamic>> getFirstRowWhere({
    required String tableName,
    required String column,
    required dynamic value,
  });

  Future<List<Map<String, dynamic>>> rawQuery(String query);

  Future<List<Map<String, dynamic>>> rawQueryWithArgs(String query, List<Object?> args);

  Future<void> execute(String sql, [List<Object?>? args]);

  Future<int> deleteRowsWhere({
    required String tableName,
    required String column,
    required dynamic value,
  });

  Future<int> getRowCount({required String tableName});

  Future<void> deleteDB();

  Future<void> onCreate(Database db, int version, String creatString);

  Future<void> onUpgrade(Database db, int oldVersion, int newVersion, String tableName, String creatString);

  Future<void> closeDatabase();
}
