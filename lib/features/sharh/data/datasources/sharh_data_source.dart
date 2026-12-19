import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/core.dart';
import '../../domain/entities/sharh_entities.dart';
import 'sharh_database_manager.dart';

class _ParsedSharhPayload {
  final String source;
  final List<(int num, String sharh)> entries;

  const _ParsedSharhPayload({required this.source, required this.entries});
}

_ParsedSharhPayload _decodeSharhGzip(Uint8List compressedBytes) {
  final decompressed = gzip.decode(compressedBytes);
  final jsonStr = utf8.decode(decompressed);
  final Map<String, dynamic> decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
  final source = (decoded['source'] as String?) ?? '';
  final rawEntries = (decoded['entries'] as List<dynamic>?) ?? const [];

  final entries = <(int, String)>[];
  for (final item in rawEntries) {
    if (item is Map<String, dynamic>) {
      final numVal = (item['num'] as num?)?.toInt();
      final textVal = (item['sharh'] as String?)?.trim();
      if (numVal != null && textVal != null && textVal.isNotEmpty) {
        entries.add((numVal, textVal));
      }
    }
  }
  return _ParsedSharhPayload(source: source, entries: entries);
}

typedef SharhDownloadProgressCallback = void Function(double progress, bool isIndexing);

abstract class ISharhDataSource {
  Future<Map<int, DownloadedSharhPackage>> getDownloadedPackages();
  Future<HadithSharhResult?> getHadithSharh(int bookId, int hadithId);
  Future<DownloadedSharhPackage> downloadAndInstallSharh(
    SharhBookConfig config, {
    SharhDownloadProgressCallback? onProgress,
  });
  Future<void> deleteSharh(int bookId);
  Future<void> deleteAllSharhs();
}

class SharhDataSource implements ISharhDataSource {
  final ISharhDatabaseManager _databaseManager;

  SharhDataSource(this._databaseManager);

  @override
  Future<Map<int, DownloadedSharhPackage>> getDownloadedPackages() async {
    final db = await _databaseManager.database;
    final rows = await db.query('sharh_packages');
    final map = <int, DownloadedSharhPackage>{};
    for (final row in rows) {
      final pkg = DownloadedSharhPackage.fromRow(row);
      map[pkg.bookId] = pkg;
    }
    return map;
  }

  @override
  Future<HadithSharhResult?> getHadithSharh(int bookId, int hadithId) async {
    final config = SharhConfig.byBookId(bookId);
    if (config == null) return null;

    final db = await _databaseManager.database;
    final pkgRows = await db.query(
      'sharh_packages',
      where: 'book_id = ?',
      whereArgs: [bookId],
      limit: 1,
    );

    if (pkgRows.isEmpty) {
      return HadithSharhResult(
        config: config,
        source: config.sharhTitleAr,
        sharhText: null,
        isPackageDownloaded: false,
      );
    }

    final source = (pkgRows.first['source'] as String?) ?? config.sharhTitleAr;
    final entryRows = await db.query(
      'sharh_entries',
      columns: ['sharh'],
      where: 'book_id = ? AND hadith_id = ?',
      whereArgs: [bookId, hadithId],
      limit: 1,
    );

    final sharhText = entryRows.isNotEmpty ? (entryRows.first['sharh'] as String?) : null;
    return HadithSharhResult(
      config: config,
      source: source,
      sharhText: sharhText,
      isPackageDownloaded: true,
    );
  }

  @override
  Future<DownloadedSharhPackage> downloadAndInstallSharh(
    SharhBookConfig config, {
    SharhDownloadProgressCallback? onProgress,
  }) async {
    final client = HttpClient()..connectionTimeout = SharhConfig.connectTimeout;
    try {
      final uri = Uri.parse(config.downloadUrl);
      final request = await client.getUrl(uri);
      final response = await request.close().timeout(SharhConfig.receiveTimeout);

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode} while downloading ${config.fileName}', uri: uri);
      }

      final totalBytes = response.contentLength > 0 ? response.contentLength : config.approxBytes;
      final builder = BytesBuilder(copy: false);
      int receivedBytes = 0;

      await for (final chunk in response) {
        builder.add(chunk);
        receivedBytes += chunk.length;
        if (onProgress != null && totalBytes > 0) {
          final ratio = (receivedBytes / totalBytes).clamp(0.0, 0.95);
          onProgress(ratio, false);
        }
      }

      final compressedBytes = builder.takeBytes();

      // Switch to indexing stage & decode off the main thread
      onProgress?.call(0.96, true);
      final parsed = await compute(_decodeSharhGzip, compressedBytes);

      final db = await _databaseManager.database;
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      await db.transaction((txn) async {
        await txn.delete('sharh_entries', where: 'book_id = ?', whereArgs: [config.bookId]);

        const int batchChunkSize = 500;
        for (int i = 0; i < parsed.entries.length; i += batchChunkSize) {
          final end = (i + batchChunkSize).clamp(0, parsed.entries.length);
          final batch = txn.batch();
          for (int j = i; j < end; j++) {
            final entry = parsed.entries[j];
            batch.insert(
              'sharh_entries',
              {
                'book_id': config.bookId,
                'hadith_id': entry.$1,
                'sharh': entry.$2,
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
          await batch.commit(noResult: true);
        }

        await txn.insert(
          'sharh_packages',
          {
            'book_id': config.bookId,
            'source': parsed.source.isNotEmpty ? parsed.source : config.sharhTitleAr,
            'entries_count': parsed.entries.length,
            'size_bytes': compressedBytes.length,
            'downloaded_at': nowMs,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      });

      onProgress?.call(1.0, false);

      return DownloadedSharhPackage(
        bookId: config.bookId,
        source: parsed.source.isNotEmpty ? parsed.source : config.sharhTitleAr,
        entriesCount: parsed.entries.length,
        sizeBytes: compressedBytes.length,
        downloadedAt: DateTime.fromMillisecondsSinceEpoch(nowMs),
      );
    } catch (e) {
      PrinterHelper.printError('Sharh download failed (${config.fileName}): $e');
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<void> deleteSharh(int bookId) async {
    final db = await _databaseManager.database;
    await db.transaction((txn) async {
      await txn.delete('sharh_entries', where: 'book_id = ?', whereArgs: [bookId]);
      await txn.delete('sharh_packages', where: 'book_id = ?', whereArgs: [bookId]);
    });
    await db.execute('VACUUM');
  }

  @override
  Future<void> deleteAllSharhs() async {
    final db = await _databaseManager.database;
    await db.transaction((txn) async {
      await txn.delete('sharh_entries');
      await txn.delete('sharh_packages');
    });
    await db.execute('VACUUM');
  }
}
