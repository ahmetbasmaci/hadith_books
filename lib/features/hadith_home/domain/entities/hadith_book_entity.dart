class HadithBookEntity {
  final int id;
  final MetadataEntity metadata;
  final List<ChapterEntity> chapters;
  final List<HadithEntity> hadiths;

  HadithBookEntity({
    required this.id,
    required this.metadata,
    required this.chapters,
    required this.hadiths,
  });

  HadithBookEntity.tempData()
      : id = 0,
        metadata = MetadataEntity.tempData(),
        chapters = [],
        hadiths = [];

  factory HadithBookEntity.fromJson(Map<String, dynamic> json) {
    return HadithBookEntity(
      id: json['id'],
      metadata: MetadataEntity.fromJson(json['metadata']),
      chapters: (json['chapters'] as List).map((chapter) => ChapterEntity.fromJson(chapter)).toList(),
      hadiths: (json['hadiths'] as List).map((hadith) => HadithEntity.fromJson(hadith)).toList(),
    );
  }

  HadithBookEntity clone() {
    return HadithBookEntity(
      id: id,
      metadata: metadata.clone(),
      chapters: List.from(chapters),
      hadiths: List.from(hadiths),
    );
  }
}

class MetadataEntity {
  final int autherId;
  final int length;
  final String name;
  final String description;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;

  MetadataEntity({
    required this.autherId,
    required this.length,
    required this.name,
    required this.description,
    this.nameAr = '',
    this.nameEn = '',
    this.descriptionAr = '',
    this.descriptionEn = '',
  });

  String localizedName(bool isArabic) {
    if (isArabic) return nameAr.isNotEmpty ? nameAr : nameEn;
    return nameEn.isNotEmpty ? nameEn : nameAr;
  }

  String localizedDescription(bool isArabic) {
    if (isArabic) return descriptionAr.isNotEmpty ? descriptionAr : descriptionEn;
    return descriptionEn.isNotEmpty ? descriptionEn : descriptionAr;
  }

  MetadataEntity.tempData()
      : autherId = 0,
        length = 0,
        name = '',
        description = '',
        nameAr = '',
        nameEn = '',
        descriptionAr = '',
        descriptionEn = '';

  factory MetadataEntity.fromJson(Map<String, dynamic> json) {
    return MetadataEntity(
      autherId: json['autherId'],
      name: json['name'],
      description: json['description'],
      length: json['length'],
    );
  }

  MetadataEntity clone() {
    return MetadataEntity(
      autherId: autherId,
      length: length,
      name: name,
      description: description,
      nameAr: nameAr,
      nameEn: nameEn,
      descriptionAr: descriptionAr,
      descriptionEn: descriptionEn,
    );
  }
}

class ChapterEntity {
  final int id;
  final int bookId;
  final String arabic;
  final String english;
  final int hadithCount;
  final int firstHadithId;
  final int lastHadithId;

  ChapterEntity({
    required this.id,
    required this.bookId,
    required this.arabic,
    required this.english,
    this.hadithCount = 0,
    this.firstHadithId = 0,
    this.lastHadithId = 0,
  });

  ChapterEntity.tempData()
      : id = 0,
        bookId = 0,
        arabic = 'this is lorem some',
        english = 'this is lorem some',
        hadithCount = 0,
        firstHadithId = 0,
        lastHadithId = 0;

  ChapterEntity.empty()
      : id = 0,
        bookId = 0,
        arabic = '',
        english = '',
        hadithCount = 0,
        firstHadithId = 0,
        lastHadithId = 0;

  factory ChapterEntity.fromJson(Map<String, dynamic> json) {
    return ChapterEntity(
      id: json['id'],
      bookId: json['bookId'],
      arabic: json['arabic'],
      english: json['english'],
      hadithCount: (json['hadithCount'] as num?)?.toInt() ?? 0,
      firstHadithId: (json['firstHadithId'] as num?)?.toInt() ?? 0,
      lastHadithId: (json['lastHadithId'] as num?)?.toInt() ?? 0,
    );
  }
}

class HadithEntity {
  final int id;
  final int chapterId;
  final int bookId;
  final String arabic;
  final HadithEnglishInfo english;
  final String babArabic;
  final String babEnglish;
  final String? gradeCode;
  final String? scholarCode;
  final int gradeCategory;

  HadithEntity({
    required this.id,
    required this.chapterId,
    required this.bookId,
    required this.arabic,
    required this.english,
    this.babArabic = '',
    this.babEnglish = '',
    this.gradeCode,
    this.scholarCode,
    this.gradeCategory = 0,
  });

  HadithEntity.tempData({required bool longText})
      : id = 0,
        chapterId = 0,
        bookId = 0,
        arabic = longText
            ? '............................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................'
            : '..................................................................................................',
        english = HadithEnglishInfo.tempData(),
        babArabic = '',
        babEnglish = '',
        gradeCode = null,
        scholarCode = null,
        gradeCategory = 0;

  factory HadithEntity.fromJson(Map<String, dynamic> json) {
    return HadithEntity(
      id: json['idInBook'] ?? json['id'],
      chapterId: json['chapterId'],
      bookId: json['bookId'],
      arabic: json['arabic'],
      english: HadithEnglishInfo.fromJson(json['english']),
      babArabic: (json['babArabic'] as String?) ?? '',
      babEnglish: (json['babEnglish'] as String?) ?? '',
      gradeCode: json['gradeCode'] as String?,
      scholarCode: json['scholarCode'] as String?,
      gradeCategory: (json['gradeCategory'] as num?)?.toInt() ?? 0,
    );
  }

  factory HadithEntity.fromJsonFavorite(Map<String, dynamic> json) {
    return HadithEntity(
      id: json['hadithId'],
      chapterId: json['chapterId'],
      bookId: json['bookId'],
      arabic: json['arabic'],
      english: HadithEnglishInfo.fromJson(json['english']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapterId': chapterId,
      'bookId': bookId,
      'arabic': arabic,
      'english': english.toJson(),
      'babArabic': babArabic,
      'babEnglish': babEnglish,
      'gradeCode': gradeCode,
      'scholarCode': scholarCode,
      'gradeCategory': gradeCategory,
    };
  }

  Map<String, Object> toJsonFavorite() {
    return {
      'hadithId': id,
      'chapterId': chapterId,
      'bookId': bookId,
      'arabic': arabic,
      'english': english.toJson(),
    };
  }
}

class HadithEnglishInfo {
  final String narrator;
  final String text;

  HadithEnglishInfo({required this.narrator, required this.text});
  HadithEnglishInfo.tempData()
      : narrator = 'narrator',
        text = 'this is lorem some english text,this is lorem some english text';

  factory HadithEnglishInfo.fromJson(Object json) {
    Map<String, dynamic> map = {};
    if (json is String) {
      map = parseEnglishString(json);
    } else if (json is Map<String, dynamic>) {
      map = json;
    }
    return HadithEnglishInfo(
      narrator: (map['narrator'] as String?) ?? '',
      text: (map['text'] as String?) ?? '',
    );
  }

  static Map<String, dynamic> parseEnglishString(String englishString) {
    String trimmed = englishString.trim().substring(1, englishString.length - 1);
    int narratorIndex = trimmed.indexOf('narrator=');
    int textIndex = trimmed.indexOf('text=');

    if (narratorIndex == -1 || textIndex == -1) {
      throw const FormatException('Invalid format for English string');
    }

    String narrator = trimmed.substring(narratorIndex + 9, textIndex).trim();
    if (narrator.endsWith(',')) {
      narrator = narrator.substring(0, narrator.length - 1);
    }
    String text = trimmed.substring(textIndex + 5).trim();

    return {
      'narrator': narrator,
      'text': text,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'narrator': narrator,
      'text': text,
    };
  }
}
