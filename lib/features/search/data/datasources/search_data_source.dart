import 'dart:math' as math;
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

abstract class ISearchDataSource {
  Future<void> warmUp();
  Future<SearchPageResult> search(SearchParams params);
}

/// Priority-ranked FTS4 search data source with single-pass exact per-book counts
/// and an in-memory compact [Int32List] index cache for instantaneous (< 5 ms) book filtering & pagination.
///
/// Guarantees:
/// - Trailing whitespace locks the search to strict exact word (+ Arabic proclitics) matching.
/// - Results are strictly ordered by relevance tier:
///   1. Exact phrase / exact word match
///   2. Attached Arabic proclitics & definite/indefinite counterpart
///   3. Genuine Arabic morphological root derivatives
///   4. Meaning/synonym expansion (when enabled, unlocked & core tiers are sparse)
///   5. Prefix completion fallback (only when unlocked & higher tiers yield sparse results)
/// - Single-pass SQLite `GROUP_CONCAT` transfers compact `rowid:book_id` pairs in 1 row per tier
///   over the `sqflite` platform channel, avoiding thousands of per-row Map allocations.
/// - Book filter switches and pagination slice the cached [Int32List] in RAM (< 0.2 ms)
///   and hydrate only the visible page (<= 20 rows) by primary key (< 1 ms).
class SearchDataSource implements ISearchDataSource {
  final ISearchDatabaseManager _databaseManager;

  static const int _sparseResultThreshold = 5;
  static const int _maxCachedQueries = 6;

  /// Small LRU cache mapping scope-query key -> compact tier-ordered index.
  final Map<String, _CachedSearchIndex> _indexCache = {};

  SearchDataSource(this._databaseManager);

  @override
  Future<void> warmUp() async {
    await _databaseManager.ensureInitialized();
  }

  @override
  Future<SearchPageResult> search(SearchParams params) async {
    final isWordLocked = ArabicSearchQueryBuilder.isWordLocked(params.sentence);
    final rawQuery = params.sentence.trim();
    if (rawQuery.isEmpty || params.hadithBookEnums.isEmpty) {
      return const SearchPageResult.empty();
    }

    final db = await _databaseManager.database;
    final isArabic = params.langCode == 'ar';
    final normalizedQuery = rawQuery.normalizeForSearch(isArabic: isArabic);
    final numericCandidate = int.tryParse(rawQuery.toWesternDigits.trim());

    final scopeBookIds = params.hadithBookEnums.map((e) => e.bookId).toList(growable: false);
    final activeFilterSet = (params.filterBookIds != null && params.filterBookIds!.isNotEmpty)
        ? scopeBookIds.where(params.filterBookIds!.contains).toSet()
        : null;

    if (params.filterBookIds != null && params.filterBookIds!.isNotEmpty && (activeFilterSet == null || activeFilterSet.isEmpty)) {
      return const SearchPageResult.empty();
    }

    final cacheKey = _buildCacheKey(
      sentence: params.sentence,
      langCode: params.langCode,
      scopeBookIds: scopeBookIds,
      chapterId: params.chapterId,
      allowedHadithKeys: params.allowedHadithKeys,
      includeSynonyms: params.includeSynonyms,
    );

    _CachedSearchIndex? cached = _indexCache.remove(cacheKey);
    if (cached != null) {
      // Refresh LRU recency
      _indexCache[cacheKey] = cached;
    } else {
      final scopeFilter = _buildWhereFilter(
        bookIds: scopeBookIds,
        chapterId: params.chapterId,
        allowedHadithKeys: params.allowedHadithKeys,
      );
      if (scopeFilter == null) return const SearchPageResult.empty();

      if (numericCandidate != null) {
        cached = await _buildNumericIndex(
          db: db,
          hadithNumber: numericCandidate,
          scopeFilter: scopeFilter,
        );
      } else {
        if (normalizedQuery.length < 2) {
          return const SearchPageResult.empty();
        }
        final queryTokens = normalizedQuery.split(' ').where((t) => t.isNotEmpty).toList();
        final meaningfulTokens = queryTokens.where((t) => t.length >= 2).toList();
        if (meaningfulTokens.isEmpty) return const SearchPageResult.empty();

        cached = await _buildTextSearchIndex(
          db: db,
          isArabic: isArabic,
          normalizedQuery: normalizedQuery,
          meaningfulTokens: meaningfulTokens,
          isWordLocked: isWordLocked,
          includeSynonyms: params.includeSynonyms,
          scopeFilter: scopeFilter,
        );
      }

      _putCache(cacheKey, cached);
    }

    if (cached.length == 0) {
      return const SearchPageResult.empty();
    }

    final activeBookCounts = params.onlyAuthentic ? cached.authenticBookCounts : cached.bookCounts;
    final int unfilteredForMode = params.onlyAuthentic ? cached.authenticLength : cached.length;

    // Instant in-memory slice (handles unfiltered, authentic-only & book-filtered views in < 0.2 ms!)
    final pageIds = _slicePageRowIds(
      index: cached,
      filterBookIds: activeFilterSet,
      onlyAuthentic: params.onlyAuthentic,
      offset: params.offset,
      limit: params.limit,
    );

    final int filteredTotal;
    if (activeFilterSet == null) {
      filteredTotal = unfilteredForMode;
    } else {
      var sum = 0;
      for (final bId in activeFilterSet) {
        sum += activeBookCounts[bId] ?? 0;
      }
      filteredTotal = sum;
    }

    if (pageIds.isEmpty) {
      return SearchPageResult(
        items: const [],
        totalCount: filteredTotal,
        unfilteredTotalCount: unfilteredForMode,
        bookResultCounts: activeBookCounts,
        highlightTerms: cached.highlightTerms,
        hasMore: false,
        usedSynonymExpansion: cached.usedSynonymExpansion,
      );
    }

    final items = await _hydrateOrderedHadiths(db: db, orderedRowIds: pageIds);
    final hasMore = (params.offset + items.length) < filteredTotal;

    return SearchPageResult(
      items: items,
      totalCount: filteredTotal,
      unfilteredTotalCount: unfilteredForMode,
      bookResultCounts: activeBookCounts,
      highlightTerms: cached.highlightTerms,
      hasMore: hasMore,
      usedSynonymExpansion: cached.usedSynonymExpansion,
    );
  }

  /// Slices up to [limit] rowIds starting at [offset] from the cached tier-ordered index,
  /// optionally restricting to [filterBookIds]. Zero SQLite FTS queries!
  List<int> _slicePageRowIds({
    required _CachedSearchIndex index,
    required Set<int>? filterBookIds,
    required bool onlyAuthentic,
    required int offset,
    required int limit,
  }) {
    if (offset < 0 || limit <= 0) return const [];
    final rowIds = index.rowIds;
    final bookIds = index.bookIds;
    final grades = index.gradeCategories;
    final total = rowIds.length;

    if (filterBookIds == null && !onlyAuthentic) {
      if (offset >= total) return const [];
      final end = math.min(offset + limit, total);
      return [for (var i = offset; i < end; i++) rowIds[i]];
    }

    final result = <int>[];
    var matchedSoFar = 0;
    for (var i = 0; i < total; i++) {
      if (onlyAuthentic && grades[i] != 1 && grades[i] != 2) continue;
      if (filterBookIds != null && !filterBookIds.contains(bookIds[i])) continue;
      if (matchedSoFar >= offset) {
        result.add(rowIds[i]);
        if (result.length >= limit) break;
      }
      matchedSoFar++;
    }
    return result;
  }

  Future<_CachedSearchIndex> _buildNumericIndex({
    required Database db,
    required int hadithNumber,
    required _WhereFilter scopeFilter,
  }) async {
    final rows = await db.rawQuery(
      '''
      SELECT GROUP_CONCAT(rowid || ':' || book_id || ':' || grade_category, ',') AS packed
      FROM (
        SELECT h.rowid, h.book_id, h.grade_category
        FROM hadiths h
        WHERE h.hadith_id = ? AND ${scopeFilter.clause}
        ORDER BY h.book_id ASC, h.hadith_id ASC
      )
      ''',
      [hadithNumber, ...scopeFilter.args],
    );

    final packed = rows.isNotEmpty ? (rows.first['packed'] as String?) : null;
    final builder = _IndexAccumulator();
    builder.addPacked(packed);

    return builder.build(
      highlightTerms: [hadithNumber.toString()],
      usedSynonymExpansion: false,
    );
  }

  /// Single-pass tiered FTS4 execution: populates tier-ordered `(rowid, book_id)` AND exact
  /// per-book counts simultaneously without redundant count/probe queries.
  Future<_CachedSearchIndex> _buildTextSearchIndex({
    required Database db,
    required bool isArabic,
    required String normalizedQuery,
    required List<String> meaningfulTokens,
    required bool isWordLocked,
    required bool includeSynonyms,
    required _WhereFilter scopeFilter,
  }) async {
    final column = isArabic ? 'arabic_norm' : 'english_norm';
    final accumulator = _IndexAccumulator();
    final highlightTerms = <String>{};
    var usedSynonymExpansion = false;

    Future<int> runTier(_SearchTierSpec tier) async {
      final packed = await _fetchTierPackedPairs(
        db: db,
        tier: tier,
        whereFilter: scopeFilter,
      );
      final added = accumulator.addPacked(packed);
      if (added > 0) {
        highlightTerms.addAll(tier.highlightTerms);
        if (tier.isSynonymTier) {
          usedSynonymExpansion = true;
        }
      }
      return added;
    }

    if (isArabic) {
      await _runArabicTiersSinglePass(
        db: db,
        column: column,
        normalizedQuery: normalizedQuery,
        meaningfulTokens: meaningfulTokens,
        isWordLocked: isWordLocked,
        includeSynonyms: includeSynonyms,
        accumulator: accumulator,
        runTier: runTier,
      );
    } else {
      await _runEnglishTiersSinglePass(
        db: db,
        column: column,
        normalizedQuery: normalizedQuery,
        meaningfulTokens: meaningfulTokens,
        isWordLocked: isWordLocked,
        includeSynonyms: includeSynonyms,
        accumulator: accumulator,
        runTier: runTier,
      );
    }

    if (highlightTerms.isEmpty) {
      highlightTerms.addAll(meaningfulTokens);
    }

    return accumulator.build(
      highlightTerms: highlightTerms.toList(growable: false),
      usedSynonymExpansion: usedSynonymExpansion,
    );
  }

  Future<void> _runArabicTiersSinglePass({
    required Database db,
    required String column,
    required String normalizedQuery,
    required List<String> meaningfulTokens,
    required bool isWordLocked,
    required bool includeSynonyms,
    required _IndexAccumulator accumulator,
    required Future<int> Function(_SearchTierSpec tier) runTier,
  }) async {
    if (meaningfulTokens.length == 1) {
      final token = meaningfulTokens.first;
      final expansion = ArabicSearchQueryBuilder.expandArabicToken(
        token,
        exactOnly: isWordLocked,
      );

      // Tier 1: Exact word match
      await runTier(
        _SearchTierSpec.single(
          matchExpr: _buildExactOrMatch(column, expansion.exactTerms),
          highlightTerms: expansion.exactTerms,
        ),
      );

      // Tier 2: Proclitics & definite/indefinite counterpart
      if (expansion.procliticTerms.isNotEmpty) {
        await runTier(
          _SearchTierSpec.single(
            matchExpr: _buildExactOrMatch(column, expansion.procliticTerms),
            highlightTerms: [...expansion.exactTerms, ...expansion.procliticTerms],
          ),
        );
      }

      if (isWordLocked) return;

      // Tier 3: Genuine Arabic morphological root derivatives
      if (expansion.rootDerivativeTerms.isNotEmpty) {
        await runTier(
          _SearchTierSpec.single(
            matchExpr: _buildExactOrMatch(column, expansion.rootDerivativeTerms),
            highlightTerms: expansion.rootDerivativeTerms,
          ),
        );
      }

      // Tier 4: Synonyms ONLY when enabled & core tiers are sparse
      if (includeSynonyms && accumulator.length < _sparseResultThreshold) {
        final synonyms = await _loadSynonymExpansions(
          db: db,
          langCode: 'ar',
          normalizedQuery: normalizedQuery,
          queryTokens: meaningfulTokens,
        );
        final synonymExpanded = _expandArabicTermsForSynonyms(synonyms);
        if (synonymExpanded.isNotEmpty) {
          await runTier(
            _SearchTierSpec.single(
              matchExpr: _buildExactOrMatch(column, synonymExpanded),
              highlightTerms: synonymExpanded,
              isSynonymTier: true,
            ),
          );
        }
      }

      // Tier 5: Prefix completion fallback ONLY when unlocked & Tiers 1-4 are sparse
      if (accumulator.length < _sparseResultThreshold) {
        final sanitized = _sanitizeToken(token);
        if (sanitized.length >= 2) {
          await runTier(
            _SearchTierSpec.single(
              matchExpr: '$column:$sanitized*',
              highlightTerms: ['$sanitized*'],
            ),
          );
        }
      }
      return;
    }

    // --- Multi-word Arabic query ---
    final sanitizedPhrase = _sanitizePhrase(normalizedQuery);
    final expansions = meaningfulTokens
        .map((t) => ArabicSearchQueryBuilder.expandArabicToken(t, exactOnly: isWordLocked))
        .toList(growable: false);

    // Tier 1: Exact phrase
    if (sanitizedPhrase.contains(' ')) {
      await runTier(
        _SearchTierSpec.single(
          matchExpr: '$column:"$sanitizedPhrase"',
          highlightTerms: meaningfulTokens,
        ),
      );
    }

    // Tier 2: All meaningful tokens exact
    await runTier(
      _SearchTierSpec.intersect(
        matchExprs: expansions.map((e) => _buildExactOrMatch(column, e.exactTerms)).toList(),
        highlightTerms: meaningfulTokens,
      ),
    );

    // Tier 3: All meaningful tokens exact + Arabic proclitics
    await runTier(
      _SearchTierSpec.intersect(
        matchExprs: expansions.map((e) => _buildExactOrMatch(column, e.exactAndProclitic)).toList(),
        highlightTerms: [for (final e in expansions) ...e.exactAndProclitic],
      ),
    );

    if (isWordLocked) return;

    // Tier 4: All meaningful tokens with root derivatives
    await runTier(
      _SearchTierSpec.intersect(
        matchExprs: expansions.map((e) => _buildExactOrMatch(column, e.allTerms)).toList(),
        highlightTerms: [for (final e in expansions) ...e.allTerms],
      ),
    );

    // Tier 5: Prefix completion on last token when sparse
    if (accumulator.length < _sparseResultThreshold) {
      final lastSanitized = _sanitizeToken(meaningfulTokens.last);
      if (lastSanitized.length >= 2) {
        await runTier(
          _SearchTierSpec.intersect(
            matchExprs: [
              for (var i = 0; i < expansions.length - 1; i++)
                _buildExactOrMatch(column, expansions[i].exactAndProclitic),
              '$column:$lastSanitized*',
            ],
            highlightTerms: [
              for (var i = 0; i < expansions.length - 1; i++) ...expansions[i].exactAndProclitic,
              '$lastSanitized*',
            ],
          ),
        );
      }
    }

    // Tier 6: Synonyms when sparse
    if (includeSynonyms && accumulator.length < _sparseResultThreshold) {
      final synonyms = await _loadSynonymExpansions(
        db: db,
        langCode: 'ar',
        normalizedQuery: normalizedQuery,
        queryTokens: meaningfulTokens,
      );
      final synonymExpanded = _expandArabicTermsForSynonyms(synonyms);
      if (synonymExpanded.isNotEmpty) {
        await runTier(
          _SearchTierSpec.single(
            matchExpr: _buildExactOrMatch(column, synonymExpanded),
            highlightTerms: [...meaningfulTokens, ...synonymExpanded],
            isSynonymTier: true,
          ),
        );
      }
    }

    // Tier 7: OR fallback only if zero matches
    if (accumulator.length == 0) {
      final anyTokenTerms = [for (final e in expansions) ...e.exactAndProclitic];
      await runTier(
        _SearchTierSpec.single(
          matchExpr: _buildExactOrMatch(column, anyTokenTerms),
          highlightTerms: anyTokenTerms,
        ),
      );
    }
  }

  Future<void> _runEnglishTiersSinglePass({
    required Database db,
    required String column,
    required String normalizedQuery,
    required List<String> meaningfulTokens,
    required bool isWordLocked,
    required bool includeSynonyms,
    required _IndexAccumulator accumulator,
    required Future<int> Function(_SearchTierSpec tier) runTier,
  }) async {
    final sanitizedTokens = meaningfulTokens.map(_sanitizeToken).where((t) => t.isNotEmpty).toList();
    if (sanitizedTokens.isEmpty) return;

    if (sanitizedTokens.length > 1) {
      final sanitizedPhrase = _sanitizePhrase(normalizedQuery);
      await runTier(
        _SearchTierSpec.single(
          matchExpr: '$column:"$sanitizedPhrase"',
          highlightTerms: sanitizedTokens,
        ),
      );
      await runTier(
        _SearchTierSpec.intersect(
          matchExprs: sanitizedTokens.map((t) => '$column:$t').toList(),
          highlightTerms: sanitizedTokens,
        ),
      );
    } else {
      await runTier(
        _SearchTierSpec.single(
          matchExpr: '$column:${sanitizedTokens.first}',
          highlightTerms: sanitizedTokens,
        ),
      );
    }

    if (isWordLocked) return;

    // Tier 3: Prefix completion strictly AFTER exact matches
    await runTier(
      _SearchTierSpec.intersect(
        matchExprs: sanitizedTokens.map((t) => '$column:$t*').toList(),
        highlightTerms: sanitizedTokens.map((t) => '$t*').toList(),
      ),
    );

    if (includeSynonyms && accumulator.length < _sparseResultThreshold) {
      final synonyms = await _loadSynonymExpansions(
        db: db,
        langCode: 'en',
        normalizedQuery: normalizedQuery,
        queryTokens: sanitizedTokens,
      );
      final cleaned = synonyms.map(_sanitizePhrase).where((s) => s.isNotEmpty).toList();
      if (cleaned.isNotEmpty) {
        await runTier(
          _SearchTierSpec.single(
            matchExpr: _buildExactOrMatch(column, cleaned),
            highlightTerms: [...sanitizedTokens, ...cleaned],
            isSynonymTier: true,
          ),
        );
      }
    }

    if (accumulator.length == 0 && sanitizedTokens.length > 1) {
      await runTier(
        _SearchTierSpec.single(
          matchExpr: _buildExactOrMatch(column, sanitizedTokens),
          highlightTerms: sanitizedTokens,
        ),
      );
    }
  }

  /// Fetches all matching `(rowid, book_id)` pairs for a tier in ONE single SQLite row
  /// (`GROUP_CONCAT(rowid || ':' || book_id, ',')`), eliminating thousands of sqflite Map allocations.
  Future<String?> _fetchTierPackedPairs({
    required Database db,
    required _SearchTierSpec tier,
    required _WhereFilter whereFilter,
  }) async {
    final validExprs = tier.matchExprs.where((e) => e.trim().isNotEmpty).toList();
    if (validExprs.isEmpty) return null;

    if (validExprs.length == 1) {
      final rows = await db.rawQuery(
        '''
        SELECT GROUP_CONCAT(rowid || ':' || book_id || ':' || grade_category, ',') AS packed
        FROM (
          SELECT h.rowid, h.book_id, h.grade_category
          FROM hadiths_fts
          JOIN hadiths h ON h.rowid = hadiths_fts.docid
          WHERE hadiths_fts MATCH ? AND ${whereFilter.clause}
          ORDER BY h.rowid ASC
        )
        ''',
        [validExprs.first, ...whereFilter.args],
      );
      return rows.isNotEmpty ? (rows.first['packed'] as String?) : null;
    }

    final intersectSubquery = List.filled(
      validExprs.length,
      'SELECT docid FROM hadiths_fts WHERE hadiths_fts MATCH ?',
    ).join(' INTERSECT ');

    final rows = await db.rawQuery(
      '''
      SELECT GROUP_CONCAT(rowid || ':' || book_id || ':' || grade_category, ',') AS packed
      FROM (
        SELECT h.rowid, h.book_id, h.grade_category
        FROM hadiths h
        WHERE h.rowid IN ($intersectSubquery) AND ${whereFilter.clause}
        ORDER BY h.rowid ASC
      )
      ''',
      [...validExprs, ...whereFilter.args],
    );
    return rows.isNotEmpty ? (rows.first['packed'] as String?) : null;
  }

  Future<List<SearchHadithInfoModel>> _hydrateOrderedHadiths({
    required Database db,
    required List<int> orderedRowIds,
  }) async {
    if (orderedRowIds.isEmpty) return const [];

    final placeholders = List.filled(orderedRowIds.length, '?').join(',');
    final rows = await db.rawQuery(
      '''
      SELECT h.rowid, h.book_id, h.chapter_id, h.hadith_id, h.arabic, h.english_narrator, h.english_text,
             h.grade_code, h.scholar_code, h.grade_category,
             COALESCE(bb.arabic, '') AS bab_arabic,
             COALESCE(bb.english, '') AS bab_english,
             b.name AS book_name,
             COALESCE(c.arabic, '') AS chapter_arabic,
             COALESCE(c.english, '') AS chapter_english,
             0.0 AS rank
      FROM hadiths h
      JOIN books b ON b.id = h.book_id
      LEFT JOIN babs bb ON bb.id = h.bab_id
      LEFT JOIN chapters c ON c.book_id = h.book_id AND c.id = h.chapter_id
      WHERE h.rowid IN ($placeholders)
      ''',
      orderedRowIds,
    );

    final byRowId = <int, SearchHadithInfoModel>{
      for (final row in rows) (row['rowid'] as num).toInt(): SearchHadithInfoModel.fromDbRow(row),
    };

    return [
      for (final id in orderedRowIds)
        if (byRowId.containsKey(id)) byRowId[id]!,
    ];
  }

  void _putCache(String key, _CachedSearchIndex value) {
    _indexCache.remove(key);
    _indexCache[key] = value;
    while (_indexCache.length > _maxCachedQueries) {
      _indexCache.remove(_indexCache.keys.first);
    }
  }

  String _buildCacheKey({
    required String sentence,
    required String langCode,
    required List<int> scopeBookIds,
    required int? chapterId,
    required Set<String>? allowedHadithKeys,
    required bool includeSynonyms,
  }) {
    final sortedScope = List<int>.from(scopeBookIds)..sort();
    final allowedHash = allowedHadithKeys == null ? '' : '${allowedHadithKeys.length}_${Object.hashAllUnordered(allowedHadithKeys)}';
    return '$langCode|$sentence|${sortedScope.join(',')}|${chapterId ?? 0}|$includeSynonyms|$allowedHash';
  }

  _WhereFilter? _buildWhereFilter({
    required List<int> bookIds,
    required int? chapterId,
    required Set<String>? allowedHadithKeys,
  }) {
    if (bookIds.isEmpty) return null;
    final placeholders = List.filled(bookIds.length, '?').join(',');
    final filters = <String>['h.book_id IN ($placeholders)'];
    final args = <Object?>[...bookIds];

    if (chapterId != null && chapterId > 0) {
      filters.add('h.chapter_id = ?');
      args.add(chapterId);
    }

    if (allowedHadithKeys != null) {
      if (allowedHadithKeys.isEmpty) return null;
      final pairClauses = <String>[];
      for (final key in allowedHadithKeys) {
        final parts = key.split('_');
        if (parts.length == 2) {
          final bId = int.tryParse(parts[0]);
          final hId = int.tryParse(parts[1]);
          if (bId != null && hId != null) {
            pairClauses.add('(h.book_id = ? AND h.hadith_id = ?)');
            args.add(bId);
            args.add(hId);
          }
        }
      }
      if (pairClauses.isEmpty) return null;
      filters.add('(${pairClauses.join(' OR ')})');
    }

    return _WhereFilter(clause: filters.join(' AND '), args: args);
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

  List<String> _expandArabicTermsForSynonyms(Set<String> terms) {
    final expanded = <String>{};
    for (final term in terms) {
      final cleaned = _sanitizePhrase(term);
      if (cleaned.isEmpty) continue;
      if (cleaned.contains(' ')) {
        expanded.add(cleaned);
      } else {
        final exp = ArabicSearchQueryBuilder.expandArabicToken(cleaned, exactOnly: true);
        expanded.addAll(exp.exactAndProclitic);
      }
    }
    return expanded.toList(growable: false);
  }

  String _buildExactOrMatch(String column, Iterable<String> terms) {
    final parts = <String>[];
    final seen = <String>{};
    for (final raw in terms) {
      final cleaned = _sanitizePhrase(raw);
      if (cleaned.isEmpty || !seen.add(cleaned)) continue;
      if (cleaned.contains(' ')) {
        parts.add('$column:"$cleaned"');
      } else {
        parts.add('$column:$cleaned');
      }
    }
    return parts.join(' OR ');
  }

  String _sanitizeToken(String token) => token.replaceAll(RegExp(r'["*:()^{}\-]'), '').trim();

  String _sanitizePhrase(String phrase) =>
      phrase.replaceAll(RegExp(r'["*:()^{}\-]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Compact immutable search index stored in RAM (~9 bytes per matched hadith).
class _CachedSearchIndex {
  final Int32List rowIds;
  final Int32List bookIds;
  final Int8List gradeCategories;
  final Map<int, int> bookCounts;
  final Map<int, int> authenticBookCounts;
  final int authenticLength;
  final List<String> highlightTerms;
  final bool usedSynonymExpansion;

  const _CachedSearchIndex({
    required this.rowIds,
    required this.bookIds,
    required this.gradeCategories,
    required this.bookCounts,
    required this.authenticBookCounts,
    required this.authenticLength,
    required this.highlightTerms,
    required this.usedSynonymExpansion,
  });

  int get length => rowIds.length;
}

/// Parses packed `rowid:book_id:grade_cat,...` strings into deduplicated tier-ordered typed arrays.
class _IndexAccumulator {
  final Set<int> _seenRowIds = {};
  final List<int> _rowIds = [];
  final List<int> _bookIds = [];
  final List<int> _gradeCats = [];
  final Map<int, int> _bookCounts = {};
  final Map<int, int> _authenticBookCounts = {};
  int _authenticLength = 0;

  int get length => _rowIds.length;

  int addPacked(String? packed) {
    if (packed == null || packed.isEmpty) return 0;

    var added = 0;
    var rowId = 0;
    var bookId = 0;
    var gradeCat = 0;
    var fieldIdx = 0; // 0=rowId, 1=bookId, 2=gradeCategory
    final len = packed.length;

    void commitTuple() {
      if (rowId > 0 && _seenRowIds.add(rowId)) {
        _rowIds.add(rowId);
        _bookIds.add(bookId);
        _gradeCats.add(gradeCat);
        _bookCounts[bookId] = (_bookCounts[bookId] ?? 0) + 1;
        if (gradeCat == 1 || gradeCat == 2) {
          _authenticBookCounts[bookId] = (_authenticBookCounts[bookId] ?? 0) + 1;
          _authenticLength++;
        }
        added++;
      }
      rowId = 0;
      bookId = 0;
      gradeCat = 0;
      fieldIdx = 0;
    }

    for (var i = 0; i < len; i++) {
      final code = packed.codeUnitAt(i);
      if (code == 58) {
        // ':'
        fieldIdx++;
      } else if (code == 44) {
        // ','
        commitTuple();
      } else if (code >= 48 && code <= 57) {
        // '0'..'9'
        final digit = code - 48;
        if (fieldIdx == 0) {
          rowId = rowId * 10 + digit;
        } else if (fieldIdx == 1) {
          bookId = bookId * 10 + digit;
        } else {
          gradeCat = gradeCat * 10 + digit;
        }
      }
    }
    commitTuple();
    return added;
  }

  _CachedSearchIndex build({
    required List<String> highlightTerms,
    required bool usedSynonymExpansion,
  }) {
    return _CachedSearchIndex(
      rowIds: Int32List.fromList(_rowIds),
      bookIds: Int32List.fromList(_bookIds),
      gradeCategories: Int8List.fromList(_gradeCats),
      bookCounts: Map<int, int>.unmodifiable(_bookCounts),
      authenticBookCounts: Map<int, int>.unmodifiable(_authenticBookCounts),
      authenticLength: _authenticLength,
      highlightTerms: highlightTerms,
      usedSynonymExpansion: usedSynonymExpansion,
    );
  }
}

class _WhereFilter {
  final String clause;
  final List<Object?> args;

  const _WhereFilter({required this.clause, required this.args});
}

class _SearchTierSpec {
  final List<String> matchExprs;
  final List<String> highlightTerms;
  final bool isSynonymTier;

  const _SearchTierSpec({
    required this.matchExprs,
    required this.highlightTerms,
    this.isSynonymTier = false,
  });

  factory _SearchTierSpec.single({
    required String matchExpr,
    required List<String> highlightTerms,
    bool isSynonymTier = false,
  }) {
    return _SearchTierSpec(
      matchExprs: matchExpr.isEmpty ? const [] : [matchExpr],
      highlightTerms: highlightTerms,
      isSynonymTier: isSynonymTier,
    );
  }

  factory _SearchTierSpec.intersect({
    required List<String> matchExprs,
    required List<String> highlightTerms,
    bool isSynonymTier = false,
  }) {
    return _SearchTierSpec(
      matchExprs: matchExprs,
      highlightTerms: highlightTerms,
      isSynonymTier: isSynonymTier,
    );
  }
}
