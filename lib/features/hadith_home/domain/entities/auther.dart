class Auther {
  int id;
  String name;
  int birthDateHijri;
  int deathDateHijri;
  String description;
  String nameAr;
  String nameEn;
  String bioAr;
  String bioEn;

  Auther({
    required this.id,
    required this.name,
    required this.birthDateHijri,
    required this.deathDateHijri,
    required this.description,
    this.nameAr = '',
    this.nameEn = '',
    this.bioAr = '',
    this.bioEn = '',
  });

  String localizedName(bool isArabic) {
    if (isArabic) return nameAr.isNotEmpty ? nameAr : nameEn;
    return nameEn.isNotEmpty ? nameEn : nameAr;
  }

  String localizedBio(bool isArabic) {
    if (isArabic) return bioAr.isNotEmpty ? bioAr : bioEn;
    return bioEn.isNotEmpty ? bioEn : bioAr;
  }

  factory Auther.fromDbRow(Map<String, dynamic> row) {
    return Auther(
      id: (row['id'] as num?)?.toInt() ?? 0,
      name: (row['key'] as String?) ?? '',
      birthDateHijri: (row['birth_hijri'] as num?)?.toInt() ?? 0,
      deathDateHijri: (row['death_hijri'] as num?)?.toInt() ?? 0,
      description: (row['key'] as String?) ?? '',
      nameAr: (row['name_ar'] as String?) ?? '',
      nameEn: (row['name_en'] as String?) ?? '',
      bioAr: (row['bio_ar'] as String?) ?? '',
      bioEn: (row['bio_en'] as String?) ?? '',
    );
  }

  factory Auther.fromJson(Map<String, dynamic> json) {
    return Auther(
      id: json['id'],
      name: json['name'],
      birthDateHijri: int.tryParse(json['birthDateHijri'] ?? "0") ?? 0,
      deathDateHijri: int.tryParse(json['deathDateHijri'] ?? "0") ?? 0,
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'birthDateHijri': birthDateHijri,
      'deathDateHijri': deathDateHijri,
      'description': description,
      'nameAr': nameAr,
      'nameEn': nameEn,
      'bioAr': bioAr,
      'bioEn': bioEn,
    };
  }

  static Auther empty() {
    return Auther(
      id: 0,
      name: '',
      birthDateHijri: 0,
      deathDateHijri: 0,
      description: '',
    );
  }
}
