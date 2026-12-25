import 'package:flutter/material.dart';
import 'package:hadith_books/core/core.dart';

class HighlightedTextHelper {
  final TextStyle highlightedTextStyle;
  final TextStyle normalTextStyle;
  final double maxWidth;
  final String text;
  final List<String> searchWords;
  final List<TextSpan> spans;
  final bool showAllContent;

  HighlightedTextHelper({
    required this.highlightedTextStyle,
    required this.normalTextStyle,
    required this.maxWidth,
    required this.text,
    required this.searchWords,
    required this.showAllContent,
  }) : spans = [];

  List<TextSpan> getSpansSentence() {
    final bool isArabic = AppConstants.context.isArabicLang;
    final normalizedTerms = _prepareTerms(isArabic: isArabic);

    if (normalizedTerms.isEmpty) {
      return [TextSpan(text: text, style: normalTextStyle)];
    }

    if (showAllContent) {
      _highlightAllWords(normalizedTerms, isArabic: isArabic);
    } else {
      _highlightSnippetWindow(normalizedTerms, isArabic: isArabic);
    }

    if (spans.isNotEmpty) return spans;
    return [TextSpan(text: text, style: normalTextStyle)];
  }

  /// Prepare normalized tokens sorted longest-first for reliable whole-word matching.
  /// Preserves a trailing `*` marker emitted exclusively by the prefix-completion fallback tier.
  List<String> _prepareTerms({required bool isArabic}) {
    final set = <String>{};
    for (final raw in searchWords) {
      final hasPrefixMarker = raw.trim().endsWith('*');
      final cleanRaw = hasPrefixMarker ? raw.trim().substring(0, raw.trim().length - 1) : raw;
      final norm = cleanRaw.normalizeForSearch(isArabic: isArabic);
      if (norm.isEmpty) continue;
      for (final token in norm.split(' ')) {
        if (token.isNotEmpty) {
          set.add(hasPrefixMarker ? '$token*' : token);
        }
      }
    }
    final list = set.toList()..sort((a, b) => b.length.compareTo(a.length));
    return list;
  }

  bool _wordMatchesAny(String word, List<String> normalizedTerms, {required bool isArabic}) {
    for (final term in normalizedTerms) {
      if (ArabicSearchQueryBuilder.matchesHighlightTerm(
        rawWord: word,
        normalizedTerm: term,
        isArabic: isArabic,
      )) {
        return true;
      }
    }
    return false;
  }

  void _highlightAllWords(List<String> normalizedTerms, {required bool isArabic}) {
    final words = text.split(RegExp(r'\s+'));
    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      if (word.isEmpty) continue;
      final isMatch = _wordMatchesAny(word, normalizedTerms, isArabic: isArabic);
      spans.add(
        TextSpan(
          text: i == words.length - 1 ? word : '$word ',
          style: isMatch ? highlightedTextStyle : normalTextStyle,
        ),
      );
    }
  }

  /// Compact snippet window centered around the first matched word (fast, O(n), no TextPainter loop).
  void _highlightSnippetWindow(List<String> normalizedTerms, {required bool isArabic}) {
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return;

    int firstMatchIndex = -1;
    for (var i = 0; i < words.length; i++) {
      if (_wordMatchesAny(words[i], normalizedTerms, isArabic: isArabic)) {
        firstMatchIndex = i;
        break;
      }
    }

    if (firstMatchIndex == -1) {
      _highlightAllWords(normalizedTerms, isArabic: isArabic);
      return;
    }

    const int wordsBefore = 12;
    const int wordsAfter = 24;
    final start = (firstMatchIndex - wordsBefore).clamp(0, words.length);
    final end = (firstMatchIndex + wordsAfter).clamp(0, words.length);

    if (start > 0) {
      spans.add(TextSpan(text: '... ', style: normalTextStyle));
    }

    for (var i = start; i < end; i++) {
      final word = words[i];
      final isMatch = _wordMatchesAny(word, normalizedTerms, isArabic: isArabic);
      spans.add(
        TextSpan(
          text: i == end - 1 ? word : '$word ',
          style: isMatch ? highlightedTextStyle : normalTextStyle,
        ),
      );
    }

    if (end < words.length) {
      spans.add(TextSpan(text: ' ...', style: normalTextStyle));
    }
  }
}
