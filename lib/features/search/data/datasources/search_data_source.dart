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

    // Numeric search -> instant indexed lookup by hadith_id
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

    // Prevent runaway FTS4 prefix scans on single-character inputs (e.g. "ا" matching 46k rows)
    if (normalizedQuery.length < 2) {
      return const SearchPageResult.empty();
    }

    final column = isArabic ? 'arabic_norm' : 'english_norm';
    final queryTokens = normalizedQuery.split(' ').where((t) => t.isNotEmpty).toList();
    if (queryTokens.isEmpty) return const SearchPageResult.empty();

    // Skip single-letter-only token sets to avoid full-corpus lockups
    final meaningfulTokens = queryTokens.where((t) => t.length >= 2).toList();
    if (meaningfulTokens.isEmpty) return const SearchPageResult.empty();

    final expandedGroups = params.includeSynonyms
        ? await _loadSynonymExpansions(
            db: db,
            langCode: isArabic ? 'ar' : 'en',
            normalizedQuery: normalizedQuery,
            queryTokens: meaningfulTokens,
          )
        : <String>{};

    final highlightTerms = <String>{...meaningfulTokens, normalizedQuery};
    final strictMatch = _buildFts4AndMatch(column, meaningfulTokens);

    // 1. Primary fast FTS4 query (LIMIT limit + 1 to detect hasMore WITHOUT expensive COUNT(*))
    var result = await _runFts4Query(
      db: db,
      matchExpression: strictMatch,
      whereFilters: whereFilters,
      filterArgs: filterArgs,
      limit: params.limit,
      offset: params.offset,
      highlightTerms: highlightTerms.toList(),
      usedSynonymExpansion: false,
    );

    // 2. Meaning-assisted synonym expansion when results are sparse or none
    if (params.includeSynonyms && expandedGroups.isNotEmpty && (result.items.length < 5 && params.offset == 0)) {
      final combinedTerms = <String>{...meaningfulTokens, ...expandedGroups};
      final broadenedMatch = _buildFts4OrMatch(column, combinedTerms);
      if (broadenedMatch.isNotEmpty) {
        final expandedResult = await _runFts4Query(
          db: db,
          matchExpression: broadenedMatch,
          whereFilters: whereFilters,
          filterArgs: filterArgs,
          limit: params.limit,
          offset: params.offset,
          highlightTerms: combinedTerms.toList(),
          usedSynonymExpansion: true,
        );
        if (expandedResult.items.length > result.items.length) {
          result = expandedResult;
        }
      }
    }

    // 3. Fallback: if multi-word AND returned 0 results, match any meaningful token via OR
    if (result.items.isEmpty && params.offset == 0 && meaningfulTokens.length > 1) {
      final orTokensMatch = _buildFts4OrMatch(column, meaningfulTokens.toSet());
      if (orTokensMatch.isNotEmpty) {
        result = await _runFts4Query(
          db: db,
          matchExpression: orTokensMatch,
          whereFilters: whereFilters,
          filterArgs: filterArgs,
          limit: params.limit,
          offset: params.offset,
          highlightTerms: meaningfulTokens,
          usedSynonymExpansion: false,
        );
      }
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
    final fetchLimit = limit + 1;
    final rows = await db.rawQuery(
      '''
      SELECT h.book_id, h.chapter_id, h.hadith_id, h.arabic, h.english_narrator, h.english_text,
             b.name AS book_name,
             COALESCE(c.arabic, '') AS chapter_arabic,
             COALESCE(c.english, '') AS chapter_english,
             0.0 AS rank
      FROM hadiths h
      JOIN books b ON b.id = h.book_id
      LEFT JOIN chapters c ON c.book_id = h.book_id AND c.id = h.chapter_id
      WHERE h.hadith_id = ? AND $whereFilters
      ORDER BY h.book_id ASC, h.hadith_id ASC
      LIMIT ? OFFSET ?
      ''',
      [hadithNumber, ...filterArgs, fetchLimit, offset],
    );

    final hasMore = rows.length > limit;
    final pageRows = hasMore ? rows.sublist(0, limit) : rows;
    final items = pageRows.map(SearchHadithInfoModel.fromDbRow).toList();
    return SearchPageResult(
      items: items,
      totalCount: hasMore ? offset + items.length + 1 : offset + items.length,
      highlightTerms: [hadithNumber.toString()],
      hasMore: hasMore,
    );
  }

  /// Fast FTS4 lookup: avoids full-corpus `COUNT(*)` and avoids temp B-tree `ORDER BY` sorting.
  /// `h.rowid` is pre-ordered by `(book_id, hadith_id)` during DB build.
  Future<SearchPageResult> _runFts4Query({
    required Database db,
    required String matchExpression,
    required String whereFilters,
    required List<Object?> filterArgs,
    required int limit,
    required int offset,
    required List<String> highlightTerms,
    required bool usedSynonymExpansion,
  }) async {
    final fetchLimit = limit + 1;
    final rows = await db.rawQuery(
      '''
      SELECT h.book_id, h.chapter_id, h.hadith_id, h.arabic, h.english_narrator, h.english_text,
             b.name AS book_name,
             COALESCE(c.arabic, '') AS chapter_arabic,
             COALESCE(c.english, '') AS chapter_english,
             0.0 AS rank
      FROM hadiths_fts
      JOIN hadiths h ON h.rowid = hadiths_fts.docid
      JOIN books b ON b.id = h.book_id
      LEFT JOIN chapters c ON c.book_id = h.book_id AND c.id = h.chapter_id
      WHERE hadiths_fts MATCH ? AND $whereFilters
      LIMIT ? OFFSET ?
      ''',
      [matchExpression, ...filterArgs, fetchLimit, offset],
    );

    if (rows.isEmpty) return const SearchPageResult.empty();

    final hasMore = rows.length > limit;
    final pageRows = hasMore ? rows.sublist(0, limit) : rows;
    final items = pageRows.map(SearchHadithInfoModel.fromDbRow).toList();

    return SearchPageResult(
      items: items,
      totalCount: hasMore ? offset + items.length + 1 : offset + items.length,
      highlightTerms: highlightTerms,
      hasMore: hasMore,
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

  String _buildFts4AndMatch(String column, List<String> tokens) {
    final sanitized = tokens.map(_sanitizeToken).where((t) => t.isNotEmpty);
    return sanitized.map((t) => '$column:$t*').join(' ');
  }

  String _buildFts4OrMatch(String column, Set<String> terms) {
    final parts = <String>[];
    for (final raw in terms) {
      final cleaned = _sanitizePhrase(raw);
      if (cleaned.isEmpty) continue;
      if (cleaned.contains(' ')) {
        parts.add('"$cleaned"');
      } else {
        parts.add('$column:$cleaned*');
      }
    }
    return parts.join(' OR ');
  }

  String _sanitizeToken(String token) => token.replaceAll(RegExp(r'["*:()^{}\-]'), '').trim();

  String _sanitizePhrase(String phrase) =>
      phrase.replaceAll(RegExp(r'["*:()^{}\-]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
}
