import 'package:sqflite/sqflite.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

abstract class ISearchDataSource {
  Future<void> warmUp();
  Future<SearchPageResult> search(SearchParams params);
}

class SearchDataSource implements ISearchDataSource {
  final ISearchDatabaseManager _databaseManager;

  SearchDataSource(this._databaseManager);

  @override
  Future<void> warmUp() async {
    await _databaseManager.ensureInitialized();
  }

  @override
  Future<SearchPageResult> search(SearchParams params) async {
    final rawQuery = params.sentence.trim();
    if (rawQuery.isEmpty || params.hadithBookEnums.isEmpty) {
      return const SearchPageResult.empty();
    }

    final db = await _databaseManager.database;
    final isArabic = params.langCode == 'ar';
    final normalizedQuery = rawQuery.normalizeForSearch(isArabic: isArabic);
    final numericCandidate = int.tryParse(rawQuery.toWesternDigits.trim());

    final bookIds = params.hadithBookEnums.map((e) => e.bookId).toList();
    final bookPlaceholders = List.filled(bookIds.length, '?').join(',');

    final List<String> filters = ['h.book_id IN ($bookPlaceholders)'];
    final List<Object?> filterArgs = [...bookIds];

    if (params.chapterId != null && params.chapterId! > 0) {
      filters.add('h.chapter_id = ?');
      filterArgs.add(params.chapterId);
    }

    // Optional restriction for favorite search (small set of bookId_hadithId keys)
    if (params.allowedHadithKeys != null) {
      if (params.allowedHadithKeys!.isEmpty) {
        return const SearchPageResult.empty();
      }
      final pairClauses = <String>[];
      for (final key in params.allowedHadithKeys!) {
        final parts = key.split('_');
        if (parts.length == 2) {
          final bId = int.tryParse(parts[0]);
          final hId = int.tryParse(parts[1]);
          if (bId != null && hId != null) {
            pairClauses.add('(h.book_id = ? AND h.hadith_id = ?)');
            filterArgs.add(bId);
            filterArgs.add(hId);
          }
        }
      }
      if (pairClauses.isEmpty) return const SearchPageResult.empty();
      filters.add('(${pairClauses.join(' OR ')})');
    }

    final whereFilters = filters.join(' AND ');

    // Pure numeric search -> fast indexed lookup by hadith_id
    if (numericCandidate != null) {
      return _searchByHadithNumber(
        db: db,
        hadithNumber: numericCandidate,
        whereFilters: whereFilters,
        filterArgs: filterArgs,
        limit: params.limit,
        offset: params.offset,
      );
    }

    if (normalizedQuery.isEmpty) {
      return const SearchPageResult.empty();
    }

    final column = isArabic ? 'arabic_norm' : 'english_norm';
    final queryTokens = normalizedQuery.split(' ').where((t) => t.isNotEmpty).toList();
    if (queryTokens.isEmpty) return const SearchPageResult.empty();

    // Expand offline synonym / concept groups for meaning-assisted search
    final expandedGroups = params.includeSynonyms
        ? await _loadSynonymExpansions(
            db: db,
            langCode: isArabic ? 'ar' : 'en',
            normalizedQuery: normalizedQuery,
            queryTokens: queryTokens,
          )
        : <String>{};

    final baseMatch = _buildStrictFtsMatch(column, queryTokens);
    final highlightTerms = <String>{...queryTokens, normalizedQuery};

    // 1. Primary query: exact + prefix match ranked by bm25
    var result = await _runFtsQuery(
      db: db,
      matchExpression: baseMatch,
      whereFilters: whereFilters,
      filterArgs: filterArgs,
      limit: params.limit,
      offset: params.offset,
      highlightTerms: highlightTerms.toList(),
      usedSynonymExpansion: false,
    );

    // 2. If meaning/synonym expansion found related terms and primary results are empty or sparse,
    //    run the broadened OR query so users discover conceptually related hadiths too.
    if (params.includeSynonyms && expandedGroups.isNotEmpty && (result.totalCount < 5 || params.offset > 0)) {
      final combinedTerms = <String>{...queryTokens, ...expandedGroups};
      final broadenedMatch = _buildBroadenedFtsMatch(column, normalizedQuery, combinedTerms);
      final expandedResult = await _runFtsQuery(
        db: db,
        matchExpression: broadenedMatch,
        whereFilters: whereFilters,
        filterArgs: filterArgs,
        limit: params.limit,
        offset: params.offset,
        highlightTerms: combinedTerms.toList(),
        usedSynonymExpansion: true,
      );
      if (expandedResult.totalCount > result.totalCount) {
        result = expandedResult;
      }
    }

    // 3. Fallback: if multi-word strict AND returned 0 results, try OR across tokens
    if (result.totalCount == 0 && queryTokens.length > 1) {
      final orTokensMatch = _buildOrTokensFtsMatch(column, queryTokens);
      result = await _runFtsQuery(
        db: db,
        matchExpression: orTokensMatch,
        whereFilters: whereFilters,
        filterArgs: filterArgs,
        limit: params.limit,
        offset: params.offset,
        highlightTerms: queryTokens,
        usedSynonymExpansion: false,
      );
    }

    return result;
  }

  Future<SearchPageResult> _searchByHadithNumber({
    required Database db,
    required int hadithNumber,
    required String whereFilters,
    required List<Object?> filterArgs,
    required int limit,
    required int offset,
  }) async {
    final countRows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM hadiths h WHERE h.hadith_id = ? AND $whereFilters',
      [hadithNumber, ...filterArgs],
    );
    final totalCount = Sqflite.firstIntValue(countRows) ?? 0;
    if (totalCount == 0) return const SearchPageResult.empty();

    final rows = await db.rawQuery(
      '''
      SELECT h.book_id, h.chapter_id, h.hadith_id, 0.0 AS rank
      FROM hadiths h
      WHERE h.hadith_id = ? AND $whereFilters
      ORDER BY h.book_id ASC, h.hadith_id ASC
      LIMIT ? OFFSET ?
      ''',
      [hadithNumber, ...filterArgs, limit, offset],
    );

    final items = rows.map(SearchHadithInfoModel.fromDbRow).toList();
    return SearchPageResult(
      items: items,
      totalCount: totalCount,
      highlightTerms: [hadithNumber.toString()],
      hasMore: offset + items.length < totalCount,
    );
  }

  Future<SearchPageResult> _runFtsQuery({
    required Database db,
    required String matchExpression,
    required String whereFilters,
    required List<Object?> filterArgs,
    required int limit,
    required int offset,
    required List<String> highlightTerms,
    required bool usedSynonymExpansion,
  }) async {
    final countRows = await db.rawQuery(
      '''
      SELECT COUNT(*) AS cnt
      FROM hadiths_fts
      JOIN hadiths h ON h.rowid = hadiths_fts.rowid
      WHERE hadiths_fts MATCH ? AND $whereFilters
      ''',
      [matchExpression, ...filterArgs],
    );
    final totalCount = Sqflite.firstIntValue(countRows) ?? 0;
    if (totalCount == 0) return const SearchPageResult.empty();

    final rows = await db.rawQuery(
      '''
      SELECT h.book_id, h.chapter_id, h.hadith_id, bm25(hadiths_fts) AS rank
      FROM hadiths_fts
      JOIN hadiths h ON h.rowid = hadiths_fts.rowid
      WHERE hadiths_fts MATCH ? AND $whereFilters
      ORDER BY rank ASC, h.book_id ASC, h.hadith_id ASC
      LIMIT ? OFFSET ?
      ''',
      [matchExpression, ...filterArgs, limit, offset],
    );

    final items = rows.map(SearchHadithInfoModel.fromDbRow).toList();
    return SearchPageResult(
      items: items,
      totalCount: totalCount,
      highlightTerms: highlightTerms,
      hasMore: offset + items.length < totalCount,
      usedSynonymExpansion: usedSynonymExpansion,
    );
  }

  Future<Set<String>> _loadSynonymExpansions({
    required Database db,
    required String langCode,
    required String normalizedQuery,
    required List<String> queryTokens,
  }) async {
    final candidates = <String>{normalizedQuery, ...queryTokens.where((t) => t.length >= 2)};
    if (candidates.isEmpty) return {};

    final placeholders = List.filled(candidates.length, '?').join(',');
    final rows = await db.rawQuery(
      '''
      SELECT DISTINCT s2.term
      FROM synonyms s1
      JOIN synonyms s2 ON s1.lang = s2.lang AND s1.group_id = s2.group_id
      WHERE s1.lang = ? AND s1.term IN ($placeholders)
      ''',
      [langCode, ...candidates],
    );

    return rows.map((r) => (r['term'] as String?) ?? '').where((t) => t.isNotEmpty).toSet();
  }

  String _escapeFtsToken(String token) => token.replaceAll('"', '""');

  String _buildStrictFtsMatch(String column, List<String> tokens) {
    final parts = tokens.map((t) => '"${_escapeFtsToken(t)}"*').join(' ');
    return '$column : $parts';
  }

  String _buildOrTokensFtsMatch(String column, List<String> tokens) {
    final parts = tokens.map((t) => '"${_escapeFtsToken(t)}"*').join(' OR ');
    return '$column : ($parts)';
  }

  String _buildBroadenedFtsMatch(String column, String fullQuery, Set<String> terms) {
    final orParts = <String>[];
    if (fullQuery.contains(' ')) {
      orParts.add('"${_escapeFtsToken(fullQuery)}"');
    }
    for (final term in terms) {
      if (term.isEmpty) continue;
      if (term.contains(' ')) {
        orParts.add('"${_escapeFtsToken(term)}"');
      } else {
        orParts.add('"${_escapeFtsToken(term)}"*');
      }
    }
    return '$column : (${orParts.join(' OR ')})';
  }
}
