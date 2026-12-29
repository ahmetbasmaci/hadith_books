import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/core/utils/hadith/hadith_text_parser.dart';

void main() {
  group('HadithTextParser.parseArabic', () {
    test('separates Bukhari sanad, companion matn, and quoted prophetic speech with zero character loss', () {
      const sample =
          'حَدَّثَنَا الْحُمَيْدِيُّ، قَالَ: حَدَّثَنَا سُفْيَانُ، قَالَ: حَدَّثَنَا يَحْيَى، عَنْ عُمَرَ بْنِ الْخَطَّابِ رَضِيَ اللَّهُ عَنْهُ قَالَ: سَمِعْتُ رَسُولَ اللَّهِ ﷺ يَقُولُ: «إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى».';
      final segments = HadithTextParser.parseArabic(sample);

      // Exact round-trip preservation including every diacritic
      expect(segments.map((s) => s.text).join(), equals(sample));
      expect(segments.any((s) => s.type == HadithSegmentType.sanad), isTrue);
      expect(segments.any((s) => s.type == HadithSegmentType.propheticSpeech), isTrue);

      final hidden = HadithTextParser.formatText(sample, hideSanad: true);
      expect(hidden.contains('الْحُمَيْدِيُّ'), isFalse);
      expect(hidden.contains('عُمَرَ بْنِ الْخَطَّابِ'), isTrue);
      expect(hidden.contains('الأَعْمَالُ بِالنِّيَّاتِ'), isTrue);
    });

    test('handles Nasai ASCII quotes with RTL mark and preserves full text', () {
      const sample =
          'أَخْبَرَنَا قُتَيْبَةُ بْنُ سَعِيدٍ، قَالَ حَدَّثَنَا سُفْيَانُ، عَنِ الزُّهْرِيِّ، عَنْ أَبِي هُرَيْرَةَ، أَنَّ النَّبِيَّ صلى الله عليه وسلم قَالَ \u200f"\u200f إِذَا اسْتَيْقَظَ أَحَدُكُمْ مِنْ نَوْمِهِ فَلْيَسْتَنْثِرْ \u200f"';
      final segments = HadithTextParser.parseArabic(sample);

      expect(segments.map((s) => s.text).join(), equals(sample));
      expect(segments.any((s) => s.type == HadithSegmentType.sanad), isTrue);
      expect(segments.any((s) => s.type == HadithSegmentType.propheticSpeech), isTrue);
    });

    test('highlights unquoted prophetic speech and stops before trailing Tirmidhi ruling', () {
      const sample =
          'عَنْ أَبِي هُرَيْرَةَ رَضِيَ اللَّهُ عَنْهُ قَالَ: قَالَ رَسُولُ اللَّهِ صلى الله عليه وسلم: الدُّنْيَا سِجْنُ الْمُؤْمِنِ وَجَنَّةُ الْكَافِرِ قال أبو عيسى هذا حديث حسن صحيح';
      final segments = HadithTextParser.parseArabic(sample);

      expect(segments.map((s) => s.text).join(), equals(sample));
      final prophetic = segments
          .where((s) => s.type == HadithSegmentType.propheticSpeech)
          .map((s) => s.text)
          .join();
      expect(prophetic.contains('الدُّنْيَا سِجْنُ الْمُؤْمِنِ'), isTrue);
      expect(prophetic.contains('قال أبو عيسى'), isFalse);
    });

    test('leaves short text without sanad or prophetic ref untouched', () {
      const sample = 'نص عام قصير لا يحتوي على سند ولا قول مقتبس';
      final segments = HadithTextParser.parseArabic(sample);
      expect(segments.length, 1);
      expect(segments.first.type, HadithSegmentType.matn);
      expect(HadithTextParser.formatText(sample, hideSanad: true), equals(sample));
    });
  });
}
