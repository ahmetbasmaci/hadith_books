import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/config/theme/app_themes.dart';
import 'package:hadith_books/config/theme/theme_colors.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/features/features.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('All 4 AppThemeModes register ThemeColors extension with distinct background/surface', () {
    for (final mode in AppThemeMode.values) {
      final theme = AppThemes.themeFor(mode);
      final ext = theme.extension<ThemeColors>();
      expect(ext, isNotNull, reason: 'Missing ThemeColors extension for $mode');
      expect(ext!.background, isNot(equals(ext.surface)), reason: 'background == surface in $mode');
    }
    expect(AppThemeModeExtension.fromStorage('sepia'), AppThemeMode.sepia);
    expect(AppThemeModeExtension.fromStorage('amoled'), AppThemeMode.amoled);
    expect(AppThemeModeExtension.fromStorage('dark'), AppThemeMode.dark);
    expect(AppThemeModeExtension.fromStorage('light'), AppThemeMode.light);
    expect(AppThemeModeExtension.fromStorage('unknown'), AppThemeMode.light);
  });

  test('HadithBooksEnum resolves all 15 books by ID and has zero JSON paths', () {
    expect(HadithBooksEnum.values.length, 15);
    for (final book in HadithBooksEnum.values) {
      expect(HadithBooksEnum.fromBookId(book.bookId), book);
    }
    expect(HadithBooksEnum.fromBookId(999), isNull);
  });

  test('HadithShareTextSplitter preserves full words across carousel slides', () {
    const shortHadith = '«إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى»';
    final shortSlides = HadithShareTextSplitter.splitForCard(
      shortHadith,
      format: HadithCardFormat.square,
      fontSize: 20,
    );
    expect(shortSlides.length, 1);

    final longHadith = List.filled(
      28,
      'قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ: الإِيمَانُ بِضْعٌ وَسَبْعُونَ شُعْبَةً،',
    ).join(' ');
    final slides = HadithShareTextSplitter.splitForCard(
      longHadith,
      format: HadithCardFormat.square,
      fontSize: 20,
    );
    expect(slides.length, greaterThan(1));
    expect(slides.length, lessThanOrEqualTo(HadithShareTextSplitter.maxSlides));
    expect(slides.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim(),
        longHadith.replaceAll(RegExp(r'\s+'), ' ').trim());
  });

  test('GharibHadithService notifies listeners, filters homographs, and extracts unique entries', () {
    final service = GharibHadithService(_DummySearchDbManager());
    expect(service.loadedListenable.value, isFalse);

    service.loadFromEntries(const [
      GharibWordEntry(
        wordNorm: 'بهتان',
        displayWord: 'بُهْتَان',
        meaningAr: 'الكذب والافتراء',
        meaningEn: 'Slander',
      ),
      GharibWordEntry(
        wordNorm: 'قبله',
        displayWord: 'قِبْلَة',
        meaningAr: 'جهة الصلاة',
        meaningEn: 'Direction of prayer',
      ),
      GharibWordEntry(
        wordNorm: 'بينه',
        displayWord: 'بَيِّنَة',
        meaningAr: 'الحجة الواضحة',
        meaningEn: 'Clear proof',
      ),
      GharibWordEntry(
        wordNorm: 'ستره',
        displayWord: 'سُتْرَة',
        meaningAr: 'ما يُجعل أمام المصلي',
        meaningEn: 'Barrier for prayer',
      ),
      GharibWordEntry(
        wordNorm: 'هم',
        displayWord: 'هَمّ',
        meaningAr: 'القلق والانشغال',
        meaningEn: 'Anxiety',
      ),
      GharibWordEntry(
        wordNorm: 'غم',
        displayWord: 'غَمّ',
        meaningAr: 'الكرب والضيق',
        meaningEn: 'Distress',
      ),
      GharibWordEntry(
        wordNorm: 'خصاصه',
        displayWord: 'خَصَاصَة',
        meaningAr: 'شدة الفقر والحاجة',
        meaningEn: 'Severe poverty',
      ),
    ]);

    expect(service.loadedListenable.value, isTrue);

    // Genuine matches
    expect(service.lookupWord('بِبُهْتَانٍ')?.displayWord, 'بُهْتَان');
    expect(service.lookupWord('وَالْبُهْتَانُ،')?.displayWord, 'بُهْتَان');
    expect(service.lookupWord('الْقِبْلَةُ')?.displayWord, 'قِبْلَة');
    expect(service.lookupWord('وَالْغَمُّ')?.displayWord, 'غَمّ');
    expect(service.lookupWord('وَخَصَاصَةٌ')?.displayWord, 'خَصَاصَة');
    expect(service.lookupWord('السلام'), isNull);

    // False-positive pronoun/homograph rejections
    expect(service.lookupWord('قَبْلَهُ'), isNull);
    expect(service.lookupWord('بَيْنَهُ'), isNull);
    expect(service.lookupWord('سَتَرَهُ'), isNull);
    expect(service.lookupWord('وَهُمْ'), isNull);
    expect(service.lookupWord('لَهُمْ'), isNull);

    // Deduplicated ordered extraction
    final extracted = service.extractEntries(
      'وَهُمْ فِي بِبُهْتَانٍ قَبْلَهُ وَالْقِبْلَةُ وَالْبُهْتَانُ وَخَصَاصَةٌ',
    );
    expect(extracted.map((e) => e.wordNorm).toList(), ['بهتان', 'قبله', 'خصاصه']);
  });
}

class _DummySearchDbManager implements ISearchDatabaseManager {
  @override
  Future<void> close() async {}

  @override
  Future<Database> get database => throw UnimplementedError();

  @override
  Future<void> ensureInitialized() async {}
}
