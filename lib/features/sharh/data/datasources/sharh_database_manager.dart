import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../../../core/config/sharh_config.dart';

abstract class ISharhDatabaseManager {
  Future<Database> get database;
  Future<void> close();
}

/// Dedicated writable SQLite database for on-demand downloaded hadith commentaries.
/// Isolated from both `hadith_search.db` (read-only) and `hadith_book.db` (favorites).
class SharhDatabaseManager implements ISharhDatabaseManager {
  Database? _db;
  Future<Database>? _openFuture;

  @override
  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _openFuture ??= _open();
    try {
      _db = await _openFuture!;
      return _db!;
    } catch (_) {
      _openFuture = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, SharhConfig.databaseFileName);
    return openDatabase(
      dbPath,
      version: SharhConfig.databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sharh_packages (
            book_id INTEGER PRIMARY KEY,
            source TEXT NOT NULL,
            entries_count INTEGER NOT NULL,
            size_bytes INTEGER NOT NULL,
            downloaded_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE sharh_entries (
            book_id INTEGER NOT NULL,
            hadith_id INTEGER NOT NULL,
            sharh TEXT NOT NULL,
            PRIMARY KEY (book_id, hadith_id)
          )
        ''');
      },
    );
  }

  @override
  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
      _openFuture = null;
    }
  }
}
