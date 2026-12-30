import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/printer_helper.dart';
import 'database_query_helper.dart';
import 'i_database_manager.dart';
import 'tables/favorite_folder_table.dart';
import 'tables/hadith_favorite_table.dart';
import 'tables/hadith_note_table.dart';
import 'tables/reading_progress_table.dart';
import 'tables/recent_search_table.dart';

class DatabaseManager implements IDatabaseManager {
  static const int _databaseVersion = 4;
  static const String _databaseName = 'hadith_book.db';
  static Database? _database;
  static const String _databaseNotOpenErrorMessage = 'Error: Database is not open !!!';
  static final RegExp _safeIdentifierRegex = RegExp(r'^[a-zA-Z0-9_]+$');

  void _assertSafeIdentifier(String identifier) {
    if (!_safeIdentifierRegex.hasMatch(identifier)) {
      throw ArgumentError('Unsafe SQL identifier rejected: $identifier');
    }
  }

  Future<Database> get _getDatabase async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (Database db, int version) async {
        await db.execute(HadithFavoriteTable.onCreateString);
        await db.execute(FavoriteFolderTable.onCreateString);
        await db.execute(FavoriteFolderTable.seedDefaultSql);
        await db.execute(HadithNoteTable.onCreateString);
        await db.execute(ReadingProgressTable.onCreateString);
        await db.execute(RecentSearchTable.onCreateString);
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        // Safe non-destructive migrations — NEVER drops existing user data.
        if (oldVersion < 3) {
          await db.execute(FavoriteFolderTable.onCreateString);
          await db.execute(FavoriteFolderTable.seedDefaultSql);
          await db.execute(HadithNoteTable.onCreateString);

          final columns = await db.rawQuery('PRAGMA table_info(${HadithFavoriteTable.tableName})');
          final hasFolderCol = columns.any((col) => col['name'] == HadithFavoriteTable.folderId);
          if (!hasFolderCol) {
            await db.execute(
              'ALTER TABLE ${HadithFavoriteTable.tableName} '
              'ADD COLUMN ${HadithFavoriteTable.folderId} INTEGER NOT NULL DEFAULT ${FavoriteFolderTable.defaultFolderId}',
            );
          }
        }
        if (oldVersion < 4) {
          await db.execute(ReadingProgressTable.onCreateString);
          await db.execute(RecentSearchTable.onCreateString);
        }
      },
    );
  }

  @override
  Future<void> onCreate(Database db, int version, String creatString) async {
    try {
      await db.execute(creatString);
    } catch (e) {
      PrinterHelper.printError(e.toString());
      throw Exception("Error: Can't create table !!! $e");
    }
  }

  @override
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion, String tableName, String creatString) async {
    await db.execute(creatString);
  }

  @override
  Future<int> insert({
    required String tableName,
    required Map<String, Object?> values,
  }) async {
    _assertSafeIdentifier(tableName);
    try {
      final db = await _getDatabase;
      if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
      return await db.insert(
        tableName,
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      PrinterHelper.printError(e.toString());
      throw Exception("Error: Can't insert data into table !!! $e");
    }
  }

  @override
  Future<int> updateById({
    required String tableName,
    required Map<String, Object?> values,
    required int id,
  }) async {
    _assertSafeIdentifier(tableName);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.update(
      tableName,
      values,
      where: 'id = ?',
      whereArgs: [id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<int> updateWhere({
    required String tableName,
    required Map<String, Object?> values,
    required String where,
    required List<Object?> whereArgs,
  }) async {
    _assertSafeIdentifier(tableName);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.update(
      tableName,
      values,
      where: where,
      whereArgs: whereArgs,
    );
  }

  @override
  Future<int> deleteById({
    required String tableName,
    required int id,
  }) async {
    _assertSafeIdentifier(tableName);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<int> deleteWhere({
    required String tableName,
    required String where,
    required List<Object?> whereArgs,
  }) async {
    _assertSafeIdentifier(tableName);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.delete(
      tableName,
      where: where,
      whereArgs: whereArgs,
    );
  }

  @override
  Future<Map<String, dynamic>?> getRowById({
    required String tableName,
    required int hadithId,
    required int bookId,
  }) async {
    _assertSafeIdentifier(tableName);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);

    final query = await db.query(
      tableName,
      where: 'hadithId = ? AND bookId = ?',
      whereArgs: [hadithId, bookId],
      limit: 1,
    );

    if (query.isEmpty) return null;
    return query.first;
  }

  @override
  Future<List<Map<String, dynamic>>> getAllRows({required String tableName}) async {
    _assertSafeIdentifier(tableName);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.query(tableName, orderBy: 'id');
  }

  @override
  Future<List<Map<String, dynamic>>> getRowsWhere({
    required String tableName,
    required String column,
    required dynamic value,
  }) async {
    _assertSafeIdentifier(tableName);
    _assertSafeIdentifier(column);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.query(
      tableName,
      where: '$column = ?',
      whereArgs: [value],
    );
  }

  @override
  Future<Map<String, dynamic>> getFirstRowWhere({
    required String tableName,
    required String column,
    required dynamic value,
  }) async {
    final data = await getRowsWhere(tableName: tableName, column: column, value: value);
    if (data.isEmpty) return <String, dynamic>{};
    return data.first;
  }

  @override
  Future<List<Map<String, dynamic>>> rawQuery(String query) async {
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.rawQuery(query);
  }

  @override
  Future<List<Map<String, dynamic>>> rawQueryWithArgs(String query, List<Object?> args) async {
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.rawQuery(query, args);
  }

  @override
  Future<void> execute(String sql, [List<Object?>? args]) async {
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    await db.execute(sql, args);
  }

  @override
  Future<int> getRowCount({required String tableName}) async {
    _assertSafeIdentifier(tableName);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    final int? count = Sqflite.firstIntValue(
      await db.rawQuery('${DatabaseQueryHelper.selectCountFrom} $tableName'),
    );
    return count ?? -1;
  }

  @override
  Future<void> deleteDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    await deleteDatabase(path);
    _database = null;
  }

  @override
  Future<int> deleteRowsWhere({
    required String tableName,
    required String column,
    required dynamic value,
  }) async {
    _assertSafeIdentifier(tableName);
    _assertSafeIdentifier(column);
    final db = await _getDatabase;
    if (!db.isOpen) throw Exception(_databaseNotOpenErrorMessage);
    return db.delete(
      tableName,
      where: '$column = ?',
      whereArgs: [value],
    );
  }

  @override
  Future<void> closeDatabase() async {
    PrinterHelper.print('Database is closed');
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
