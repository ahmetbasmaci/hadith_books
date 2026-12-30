import '../models/hadith_card_template.dart';

/// Splits long hadith texts at natural punctuation/word boundaries into
/// balanced carousel slides (`1/N`, `2/N`, ...) without losing a single word.
class HadithShareTextSplitter {
  HadithShareTextSplitter._();

  static const int maxSlides = 6;

  /// Returns comfortable character budget for one card adjusted by format and font size.
  static int budgetFor({
    required HadithCardFormat format,
    required double fontSize,
  }) {
    final baseChars = format == HadithCardFormat.story ? 560 : 340;
    final scale = (18.0 / fontSize.clamp(12.0, 32.0)).clamp(0.55, 1.45);
    return (baseChars * scale).round().clamp(140, 820);
  }

  static List<String> splitForCard(
    String rawText, {
    required HadithCardFormat format,
    required double fontSize,
  }) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return const [''];

    final budget = budgetFor(format: format, fontSize: fontSize);
    if (trimmed.length <= budget) {
      return [trimmed];
    }

    final slides = <String>[];
    int start = 0;
    final len = trimmed.length;

    while (start < len && slides.length < maxSlides) {
      final remaining = len - start;
      if (remaining <= budget || slides.length == maxSlides - 1) {
        slides.add(trimmed.substring(start).trim());
        break;
      }

      final hardEnd = (start + budget).clamp(start + 1, len);
      int splitAt = -1;

      // Prefer natural sentence/clause breaks in the last 45% of the window
      final searchFrom = start + (budget * 0.55).round();
      for (int i = hardEnd - 1; i >= searchFrom; i--) {
        final ch = trimmed[i];
        if (ch == '.' || ch == '؟' || ch == '!' || ch == '؛' || ch == '،' || ch == '\n') {
          splitAt = i + 1;
          break;
        }
      }

      // Fallback to nearest whitespace before hardEnd
      if (splitAt == -1) {
        for (int i = hardEnd - 1; i > start + 20; i--) {
          if (trimmed[i] == ' ') {
            splitAt = i;
            break;
          }
        }
      }

      if (splitAt <= start) {
        splitAt = hardEnd;
      }

      final chunk = trimmed.substring(start, splitAt).trim();
      if (chunk.isNotEmpty) {
        slides.add(chunk);
      }
      start = splitAt;
      while (start < len && trimmed[start] == ' ') {
        start++;
      }
    }

    return slides.isEmpty ? [trimmed] : slides;
  }
}
