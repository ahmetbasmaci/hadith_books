import '../../../hadith_home/domain/entities/hadith_book_entity.dart';

class TopicEntity {
  final int id;
  final String slug;
  final String icon;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final int sortOrder;
  final int hadithCount;

  const TopicEntity({
    required this.id,
    required this.slug,
    required this.icon,
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.sortOrder,
    required this.hadithCount,
  });

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String subtitle(bool isArabic) => isArabic ? subtitleAr : subtitleEn;

  factory TopicEntity.fromDbRow(Map<String, dynamic> row) {
    return TopicEntity(
      id: (row['id'] as num?)?.toInt() ?? 0,
      slug: (row['slug'] as String?) ?? '',
      icon: (row['icon'] as String?) ?? 'menu_book',
      titleAr: (row['title_ar'] as String?) ?? '',
      titleEn: (row['title_en'] as String?) ?? '',
      subtitleAr: (row['subtitle_ar'] as String?) ?? '',
      subtitleEn: (row['subtitle_en'] as String?) ?? '',
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      hadithCount: (row['hadith_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class TopicHadithEntry {
  final HadithEntity hadith;
  final HadithBookEntity bookShell;

  const TopicHadithEntry({
    required this.hadith,
    required this.bookShell,
  });
}
