/// Sub-chapter (`Bab`) title metadata.
/// Data is now stored natively inside the unified SQLite database (`babs` table)
/// and joined directly into `HadithEntity` — zero JSON assets or RAM maps.
class HadithBab {
  final String arabic;
  final String english;

  const HadithBab({
    required this.arabic,
    required this.english,
  });

  String title(bool isArabic) {
    if (isArabic) return arabic.isNotEmpty ? arabic : english;
    return english.isNotEmpty ? english : arabic;
  }
}

abstract class IHadithBabService {
  Future<void> ensureLoaded();
  HadithBab? getBab(int bookId, int hadithId);
}

/// Lightweight no-op compatibility facade (all bab titles are joined in SQLite).
class HadithBabService implements IHadithBabService {
  @override
  Future<void> ensureLoaded() async {}

  @override
  HadithBab? getBab(int bookId, int hadithId) => null;
}
