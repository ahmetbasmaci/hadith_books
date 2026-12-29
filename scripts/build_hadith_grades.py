#!/usr/bin/env python3
"""Build compact offline hadith authenticity grading dataset (assets/database/hadith_grades.json.gz).

Source: https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-<slug>.min.json
Strictly uses mainstream Sunni / Ash'ari / Maturidi / Azhari / Shami scholars ONLY:
  - Abu Dawud (3): Shuaib Al Arnaut, Muhammad Muhyi Al-Din Abdul Hamid
  - Tirmidhi (4):  Bashar Awad Maarouf, Ahmad Muhammad Shakir
  - Nasai (5):     Abd al-Fattah Abu Ghuddah
  - Ibn Majah (6): Shuaib Al Arnaut, Muhammad Fouad Abd al-Baqi
Bukhari (1) and Muslim (2) are inherently Sahih and handled directly in Dart.
"""

import gzip
import json
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_PATH = ROOT / "assets" / "database" / "hadith_grades.json.gz"

BOOK_MAP = {
    "abudawud": 3,
    "tirmidhi": 4,
    "nasai": 5,
    "ibnmajah": 6,
}

# Strict allowlist ordered by preference (per book or globally)
SCHOLAR_ALLOWLIST = [
    ("abu ghuddah", "abughuddah"),
    ("shuaib al arnaut", "arnaut"),
    ("shuayb al arnaut", "arnaut"),
    ("bashar awad maarouf", "maarouf"),
    ("muhammad muhyi al-din abdul hamid", "abdulhamid"),
    ("ahmad muhammad shakir", "shakir"),
    ("ahmad shakir", "shakir"),
    ("muhammad fouad abd al-baqi", "baqi"),
    ("abd al-baqi", "baqi"),
    ("abdul baqi", "baqi"),
]


def match_allowed_scholar(name: str) -> tuple[int, str] | None:
    low = name.strip().lower()
    for rank, (needle, code) in enumerate(SCHOLAR_ALLOWLIST):
        if needle in low:
            return (rank, code)
    return None


def normalize_grade(grade: str) -> str | None:
    low = grade.strip().lower()
    if not low:
        return None
    if "mawdu" in low or "fabricated" in low or "batil" in low:
        return "M"
    if "daif jiddan" in low or "very weak" in low or "munkar" in low or "matruk" in low:
        return "DJ"
    if "hasan sahih" in low:
        return "HS"
    if "sahih lighairihi" in low or "sahih li ghairihi" in low:
        return "SG"
    if "hasan lighairihi" in low or "hasan li ghairihi" in low:
        return "HG"
    if "mawquf" in low or "maqtu" in low:
        return "MQ"
    if "daif" in low or "da'if" in low or "weak" in low or "shadh" in low:
        return "D"
    if "hasan" in low:
        return "H"
    if "sahih" in low:
        return "S"
    return None


def main() -> None:
    result: dict[str, dict[str, list[str]]] = {}
    scholar_counts: dict[str, int] = {}
    total = 0

    for slug, book_id in BOOK_MAP.items():
        url = f"https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/ara-{slug}.min.json"
        print(f"Fetching {slug} ({url})...")
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(req, timeout=30) as resp:
            data = json.loads(resp.read().decode("utf-8"))

        book_entries: dict[str, list[str]] = {}
        for h in data.get("hadiths", []):
            grades = h.get("grades") or []
            if not grades:
                continue
            num_raw = h.get("arabicnumber")
            if num_raw is None:
                continue
            try:
                hadith_id = int(float(num_raw))
            except (ValueError, TypeError):
                continue
            if hadith_id <= 0:
                continue

            # STRICT allowlist filter: reject every scholar not in SCHOLAR_ALLOWLIST
            candidates: list[tuple[int, str, str]] = []
            for g in grades:
                matched = match_allowed_scholar(g.get("name", ""))
                if matched is None:
                    continue
                rank, s_code = matched
                g_code = normalize_grade(g.get("grade", ""))
                if g_code:
                    candidates.append((rank, g_code, s_code))

            if not candidates:
                continue
            candidates.sort(key=lambda x: x[0])
            _, g_code, s_code = candidates[0]
            book_entries[str(hadith_id)] = [g_code, s_code]
            scholar_counts[s_code] = scholar_counts.get(s_code, 0) + 1

        result[str(book_id)] = book_entries
        total += len(book_entries)
        print(f"  -> {slug} (bookId={book_id}): {len(book_entries)} graded entries")

    # Safety assertion: ensure zero disallowed scholars
    for disallowed in ("albani", "hilali", "zubair"):
        assert disallowed not in scholar_counts, f"Disallowed scholar found: {disallowed}"

    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    raw = json.dumps(result, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    with gzip.open(OUT_PATH, "wb", compresslevel=9) as f:
        f.write(raw)

    size_kb = OUT_PATH.stat().st_size / 1024
    print(f"Scholar distribution: {scholar_counts}")
    print(f"Wrote {OUT_PATH} ({total} total entries, {size_kb:.1f} KB gzipped)")


if __name__ == "__main__":
    main()
