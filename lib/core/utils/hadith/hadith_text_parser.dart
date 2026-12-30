import 'dart:collection';

enum HadithSegmentType { sanad, matn, propheticSpeech }

class HadithTextSegment {
  final String text;
  final HadithSegmentType type;

  const HadithTextSegment({required this.text, required this.type});
}

/// Parses classical Arabic hadith text into Sanad (chain of narration),
/// Matn (body/narrator context), and direct Prophetic speech (ﷺ),
/// strictly preserving 100% of original characters and diacritics (tashkeel).
class HadithTextParser {
  HadithTextParser._();

  static const Set<int> _diacriticCodeUnits = {
    0x0640, // tatweel
    0x064B, 0x064C, 0x064D, 0x064E, 0x064F, 0x0650, 0x0651, 0x0652,
    0x0653, 0x0654, 0x0655, 0x0656, 0x0657, 0x0658, 0x0659, 0x065A,
    0x065B, 0x065C, 0x065D, 0x065E, 0x065F,
    0x0670,
    0x06D6, 0x06D7, 0x06D8, 0x06D9, 0x06DA, 0x06DB, 0x06DC,
    0x06DF, 0x06E0, 0x06E1, 0x06E2, 0x06E3, 0x06E4, 0x06E7, 0x06E8, 0x06EA,
    0x06EB, 0x06EC, 0x06ED,
    0x200E, 0x200F,
  };

  static final RegExp _sanadStartRegex = RegExp(
    r'^\s*(وحدثنا|وحدثني|حدثنا|حدثني|واخبرنا|واخبرني|اخبرنا|اخبرني|انبانا|انباني)',
  );

  static final RegExp _companionMarkerRegex = RegExp(
    r'(رضي الله عنه|رضي الله عنها|رضي الله عنهما|رضي الله عنهم|'
    r'ان النبي|ان رسول الله|سمعت رسول الله|سمعت النبي|قال رسول الله|قال النبي|'
    r'سالت رسول الله|سالت النبي|كان رسول الله|كان النبي|اتيت النبي|جاء .* الى النبي)',
  );

  static final RegExp _propheticRefRegex = RegExp(
    r'(النبي|رسول الله|صلى الله عليه|ﷺ|\uFDFA)',
  );

  static final RegExp _anRegex = RegExp(r'(?:^|[\s،,؛:.\-—])عن\s+');

  static final RegExp _propheticOpenerRegex = RegExp(
    r'(?:قال\s+رسول\s+الله\s*(?:صلى\s+الله\s+عليه\s*(?:و\s*سلم)?|ﷺ|\uFDFA)\s*[:،,]?\s*|'
    r'قال\s+النبي\s*(?:صلى\s+الله\s+عليه\s*(?:و\s*سلم)?|ﷺ|\uFDFA)\s*[:،,]?\s*|'
    r'(?:صلى\s+الله\s+عليه\s*(?:و\s*سلم)?|ﷺ|\uFDFA)\s+(?:قال|يقول)\s*[:،,]?\s*)',
  );

  static final RegExp _trailingCommentaryRegex = RegExp(
    r'(?:\s+(?:قال\s+ابو\s+عيسى|قال\s+الترمذي|قال\s+ابو\s+داود|رواه\s+|متفق\s+عليه|اخرجه\s+))',
  );

  static final RegExp _leadingPunctTrim = RegExp(r'^[\s،,؛:.\-—]+');
  static const int _maxParseCache = 120;
  static final LinkedHashMap<String, List<HadithTextSegment>> _parseCache = LinkedHashMap();

  /// Builds a stripped string and a map from each stripped character index
  /// back to its original index inside [original].
  static (String, List<int>) _stripWithIndexMap(String original) {
    final buf = StringBuffer();
    final map = <int>[];
    for (int i = 0; i < original.length; i++) {
      final cu = original.codeUnitAt(i);
      if (_diacriticCodeUnits.contains(cu)) continue;
      String ch = original[i];
      if (ch == 'أ' || ch == 'إ' || ch == 'آ' || ch == 'ٱ') {
        ch = 'ا';
      }
      buf.write(ch);
      map.add(i);
    }
    return (buf.toString(), map);
  }

  /// Parses an Arabic hadith string into ordered segments.
  /// Concatenating all segment texts ALWAYS equals the exact original [text].
  static List<HadithTextSegment> parseArabic(String text) {
    if (text.trim().isEmpty) {
      return [HadithTextSegment(text: text, type: HadithSegmentType.matn)];
    }

    final cached = _parseCache.remove(text);
    if (cached != null) {
      _parseCache[text] = cached;
      return cached;
    }

    final (stripped, indexMap) = _stripWithIndexMap(text);
    if (stripped.isEmpty || indexMap.isEmpty) {
      return [HadithTextSegment(text: text, type: HadithSegmentType.matn)];
    }

    // Step A: Find Sanad boundary in original coordinates (0 means no Sanad detected)
    final sanadEndOrig = _detectSanadEnd(text, stripped, indexMap);

    final segments = <HadithTextSegment>[];
    String bodyText = text;
    if (sanadEndOrig > 0 && sanadEndOrig < text.length) {
      final sanadPart = text.substring(0, sanadEndOrig);
      final restPart = text.substring(sanadEndOrig);
      if (sanadPart.isNotEmpty && restPart.trim().length >= 15) {
        segments.add(HadithTextSegment(text: sanadPart, type: HadithSegmentType.sanad));
        bodyText = restPart;
      }
    }

    // Step B: Split remaining body into matn / propheticSpeech
    segments.addAll(_splitPropheticSpeech(bodyText));

    // Merge consecutive segments of identical type
    final merged = <HadithTextSegment>[];
    for (final seg in segments) {
      if (seg.text.isEmpty) continue;
      if (merged.isNotEmpty && merged.last.type == seg.type) {
        merged[merged.length - 1] = HadithTextSegment(
          text: merged.last.text + seg.text,
          type: seg.type,
        );
      } else {
        merged.add(seg);
      }
    }

    final result = merged.isEmpty
        ? [HadithTextSegment(text: text, type: HadithSegmentType.matn)]
        : List<HadithTextSegment>.unmodifiable(merged);

    _parseCache[text] = result;
    if (_parseCache.length > _maxParseCache) {
      _parseCache.remove(_parseCache.keys.first);
    }
    return result;
  }

  static int _detectSanadEnd(String original, String stripped, List<int> indexMap) {
    final startsWithSanad = _sanadStartRegex.hasMatch(stripped);
    final markerMatch = _companionMarkerRegex.firstMatch(stripped);

    int anCountBeforeMarker = 0;
    final searchEnd = markerMatch?.start ?? stripped.length;
    for (final _ in _anRegex.allMatches(stripped.substring(0, searchEnd))) {
      anCountBeforeMarker++;
    }

    if (!startsWithSanad && anCountBeforeMarker < 2) {
      return 0;
    }

    int splitStrippedIdx = 0;
    if (markerMatch != null) {
      final beforeMarker = stripped.substring(0, markerMatch.start);
      final anMatches = _anRegex.allMatches(beforeMarker).toList();
      if (anMatches.isNotEmpty) {
        // Keep the last "عن <Companion>" visible!
        final lastAn = anMatches.last;
        final offsetInLast = lastAn.group(0)!.indexOf('عن');
        splitStrippedIdx = lastAn.start + (offsetInLast >= 0 ? offsetInLast : 0);
      } else {
        // Otherwise cut right before the marker (e.g., سمعت رسول الله)
        splitStrippedIdx = markerMatch.start;
      }
    } else {
      // No explicit companion marker — only split if text starts withحدثنا/أخبرنا and has quotes
      final qIdx = stripped.indexOf('«');
      final dqIdx = stripped.indexOf('"');
      final candidate = (qIdx > 0 && dqIdx > 0)
          ? (qIdx < dqIdx ? qIdx : dqIdx)
          : (qIdx > 0 ? qIdx : dqIdx);
      if (candidate > 0) {
        final beforeQuote = stripped.substring(0, candidate);
        final anMatches = _anRegex.allMatches(beforeQuote).toList();
        if (anMatches.isNotEmpty) {
          final lastAn = anMatches.last;
          final offsetInLast = lastAn.group(0)!.indexOf('عن');
          splitStrippedIdx = lastAn.start + (offsetInLast >= 0 ? offsetInLast : 0);
        }
      }
    }

    if (splitStrippedIdx <= 0 || splitStrippedIdx >= indexMap.length) {
      return 0;
    }

    // Safety cap: never classify > 75% of the hadith as Sanad
    final origIdx = indexMap[splitStrippedIdx];
    if (origIdx <= 0 || origIdx > (original.length * 0.75)) {
      return 0;
    }

    return origIdx;
  }

  static List<HadithTextSegment> _splitPropheticSpeech(String body) {
    final (stripped, indexMap) = _stripWithIndexMap(body);
    if (!_propheticRefRegex.hasMatch(stripped)) {
      return [HadithTextSegment(text: body, type: HadithSegmentType.matn)];
    }

    // Priority 1: Explicit quotes «...» or "..."
    final quoted = _extractQuotedRanges(body);
    if (quoted.isNotEmpty) {
      final result = <HadithTextSegment>[];
      int cursor = 0;
      for (final (start, end) in quoted) {
        if (start > cursor) {
          result.add(HadithTextSegment(text: body.substring(cursor, start), type: HadithSegmentType.matn));
        }
        result.add(HadithTextSegment(text: body.substring(start, end), type: HadithSegmentType.propheticSpeech));
        cursor = end;
      }
      if (cursor < body.length) {
        result.add(HadithTextSegment(text: body.substring(cursor), type: HadithSegmentType.matn));
      }
      return result;
    }

    // Priority 2: Unquoted speech following Prophetic opener
    final opener = _propheticOpenerRegex.firstMatch(stripped);
    if (opener != null && opener.end < indexMap.length) {
      final speechStartOrig = indexMap[opener.end];
      int speechEndOrig = body.length;

      final afterStripped = stripped.substring(opener.end);
      final trailing = _trailingCommentaryRegex.firstMatch(afterStripped);
      if (trailing != null && (opener.end + trailing.start) < indexMap.length) {
        speechEndOrig = indexMap[opener.end + trailing.start];
      }

      if (speechStartOrig < speechEndOrig && body.substring(speechStartOrig, speechEndOrig).trim().length >= 4) {
        final result = <HadithTextSegment>[];
        if (speechStartOrig > 0) {
          result.add(HadithTextSegment(text: body.substring(0, speechStartOrig), type: HadithSegmentType.matn));
        }
        result.add(HadithTextSegment(
          text: body.substring(speechStartOrig, speechEndOrig),
          type: HadithSegmentType.propheticSpeech,
        ));
        if (speechEndOrig < body.length) {
          result.add(HadithTextSegment(text: body.substring(speechEndOrig), type: HadithSegmentType.matn));
        }
        return result;
      }
    }

    return [HadithTextSegment(text: body, type: HadithSegmentType.matn)];
  }

  static List<(int, int)> _extractQuotedRanges(String text) {
    final ranges = <(int, int)>[];

    // Check «...» first
    int pos = 0;
    while (pos < text.length) {
      final open = text.indexOf('«', pos);
      if (open == -1) break;
      final close = text.indexOf('»', open + 1);
      if (close == -1) break;
      if (close - open >= 4) {
        ranges.add((open, close + 1));
      }
      pos = close + 1;
    }
    if (ranges.isNotEmpty) return ranges;

    // Fallback to ASCII double quotes "..."
    pos = 0;
    while (pos < text.length) {
      final open = text.indexOf('"', pos);
      if (open == -1) break;
      final close = text.indexOf('"', open + 1);
      if (close == -1) break;
      if (close - open >= 4) {
        ranges.add((open, close + 1));
      }
      pos = close + 1;
    }
    return ranges;
  }

  /// Returns formatted text with Sanad removed when [hideSanad] is true.
  static String formatText(String text, {required bool hideSanad}) {
    if (!hideSanad) return text;
    final segments = parseArabic(text);
    final kept = segments.where((s) => s.type != HadithSegmentType.sanad).map((s) => s.text).join();
    final trimmed = kept.replaceFirst(_leadingPunctTrim, '').trim();
    return trimmed.isNotEmpty ? trimmed : text;
  }
}
