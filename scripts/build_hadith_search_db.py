#!/usr/bin/env python3
"""
Builds a pre-indexed SQLite FTS5 search database from assets/database/books/*.json.gz
and writes it as assets/database/hadith_search.db.gz (plus prints benchmark & size stats).

Features:
- External-content FTS5 index (no duplicate text storage) with unicode61 tokenizer.
- Full Arabic normalization: strips tashkeel, tatweel, Quranic marks, punctuation;
  unifies alef forms (أ إ آ ٱ -> ا), taa marbuta (ة -> ه), alef maqsura (ى -> ي),
  hamza carriers (ؤ ئ -> ء or normalized).
- Lowercase normalization for English narrator + text.
- Built-in offline synonym/concept groups table (`synonyms`) for lightweight
  meaning-based query expansion alongside bm25 relevance ranking.
"""

import gzip
import json
import os
import re
import sqlite3
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOKS_DIR = ROOT / "assets" / "database" / "books"
OUT_DB = ROOT / "assets" / "database" / "hadith_search.db"
OUT_DB_GZ = ROOT / "assets" / "database" / "hadith_search.db.gz"

SCHEMA_VERSION = 1

# Unicode ranges to strip: tashkeel, Quranic annotations, tatweel, directional marks
STRIP_CHARS_RE = re.compile(
    "["
    "\u0610-\u061A"
    "\u0640"
    "\u064B-\u065F"
    "\u0670"
    "\u06D6-\u06ED"
    "\u200B-\u200F"
    "\u202A-\u202E"
    "\u2066-\u2069"
    "]"
)

NON_ALNUM_AR_RE = re.compile(r"[^\u0621-\u063A\u0641-\u064A0-9\s]")
NON_ALNUM_EN_RE = re.compile(r"[^a-z0-9\s]")
MULTI_SPACE_RE = re.compile(r"\s+")


def normalize_arabic(text: str) -> str:
    if not text:
        return ""
    s = STRIP_CHARS_RE.sub("", text)
    s = (
        s.replace("ٱ", "ا")
        .replace("أ", "ا")
        .replace("إ", "ا")
        .replace("آ", "ا")
        .replace("ى", "ي")
        .replace("ة", "ه")
    )
    s = NON_ALNUM_AR_RE.sub(" ", s)
    return MULTI_SPACE_RE.sub(" ", s).strip()


def normalize_english(text: str) -> str:
    if not text:
        return ""
    s = text.lower()
    s = NON_ALNUM_EN_RE.sub(" ", s)
    return MULTI_SPACE_RE.sub(" ", s).strip()


# Lightweight offline synonym/concept groups for meaning-based query expansion.
# Stored in SQLite so the Flutter app can expand user queries without ML models.
ARABIC_SYNONYM_GROUPS = [
    ["بر الوالدين", "الوالدين", "ابويه", "والديه", "امه", "ابيه", "عقوق"],
    ["الصلاة", "صلاه", "ركوع", "سجود", "تسليم", "وضوء", "طهاره"],
    ["الزكاة", "زكاه", "صدقه", "انفاق", "يتصدق", "تصدق"],
    ["الصوم", "صيام", "رمضان", "افطار", "سحور", "صائم"],
    ["الحج", "عمره", "طواف", "سعي", "احرام", "عرفه", "الكعبه"],
    ["النية", "نيه", "الاعمال", "اعمال", "اخلاص", "مقصد"],
    ["الرحمة", "رحمه", "ارحموا", "يرحم", "رفق", "شفقه"],
    ["الصدق", "صدق", "صادق", "كذب", "كاذب", "امانه", "خائن"],
    ["الصبر", "صبر", "صابر", "احتساب", "ابتلاء", "بلاء", "مصيبه"],
    ["الدعاء", "دعاء", "يدعو", "ادعوا", "مناجاه", "استجابه"],
    ["التوبة", "توبه", "استغفار", "مغفره", "ذنب", "يتوب", "يغفر"],
    ["الجنة", "جنه", "الفردوس", "نعيم", "النار", "جهنم", "عذاب"],
    ["الرزق", "رزق", "البركه", "بركه", "الغنى", "الفقر", "القناعه"],
    ["الغضب", "غضب", "يغضب", "تغضب", "كظم", "حلم", "صفح", "عفو"],
    ["الجار", "جار", "جيران", "جواره", "الضيف", "اكرام الضيف"],
    ["الغيبة", "غيبه", "نميمه", "بهتان", "اللسان", "الصمت"],
    ["العلم", "علم", "علماء", "طالب العلم", "تفقه", "فقه", "حكمه"],
    ["النكاح", "زواج", "نكاح", "مهر", "الزوج", "الزوجه", "الاسره"],
    ["الطلاق", "طلاق", "عده", "خلع", "فراق"],
    ["البيع", "بيع", "شراء", "تجاره", "ربا", "غش", "دين", "قرض"],
    ["الظلم", "ظلم", "ظالم", "مظلوم", "عدل", "قسط", "حق"],
    ["التوكل", "توكل", "يقين", "ايمان", "تقوى", "خشيه", "ورع"],
    ["الذكر", "ذكر", "تسبيح", "تحميد", "تهليل", "تكبير", "استغفار"],
    ["الموت", "موت", "جنازه", "قبر", "عذاب القبر", "القيامه", "البعث"],
    ["الشكر", "شكر", "حمد", "نعمه", "الحمد"],
    ["الحياء", "حياء", "عفه", "ستر", "ادب", "خلق", "اخلاق"],
    ["الرحم", "صله الرحم", "قرابه", "اقارب", "قطيعه"],
    ["اليتيم", "يتيم", "كفاله اليتيم", "الارمله", "المسكين"],
]

ENGLISH_SYNONYM_GROUPS = [
    ["parents", "mother", "father", "filial", "kindness to parents"],
    ["prayer", "salah", "salat", "prostration", "bowing", "ablution", "wudu"],
    ["charity", "zakat", "sadaqah", "alms", "spend in charity"],
    ["fasting", "fast", "sawm", "ramadan", "suhoor", "iftar"],
    ["pilgrimage", "hajj", "umrah", "tawaf", "kaaba", "arafat", "ihram"],
    ["intention", "niyyah", "deeds", "sincerity", "motives"],
    ["mercy", "merciful", "compassion", "kindness", "gentleness"],
    ["truth", "truthfulness", "honest", "lie", "lying", "trustworthiness"],
    ["patience", "patient", "sabr", "perseverance", "calamity", "affliction"],
    ["supplication", "dua", "pray", "invocation", "ask allah"],
    ["repentance", "repent", "forgiveness", "forgive", "sin", "istighfar"],
    ["paradise", "jannah", "heaven", "hellfire", "jahannam", "fire"],
    ["provision", "rizq", "sustenance", "blessing", "barakah", "wealth", "poverty"],
    ["anger", "angry", "forgive", "pardon", "forbearance"],
    ["neighbor", "neighbour", "guest", "hospitality"],
    ["backbiting", "gossip", "slander", "tongue", "silence"],
    ["knowledge", "scholar", "learn", "wisdom", "understanding"],
    ["marriage", "nikah", "wife", "husband", "dowry", "mahr"],
    ["trade", "sale", "business", "usury", "riba", "cheat", "debt", "loan"],
    ["oppression", "injustice", "justice", "fair", "wrong"],
    ["remembrance", "dhikr", "praise", "tasbih", "takbir"],
    ["death", "funeral", "grave", "resurrection", "day of judgment", "hereafter"],
    ["gratitude", "thankful", "grateful", "blessing"],
    ["modesty", "shyness", "character", "manners", "ethics", "morals"],
    ["orphan", "widow", "poor", "needy"],
    ["kinship", "relatives", "family ties"],
]


def build_database() -> None:
    start = time.time()
    book_files = sorted(BOOKS_DIR.glob("*.json.gz"))
    if not book_files:
        print(f"ERROR: No .json.gz files found in {BOOKS_DIR}", file=sys.stderr)
        sys.exit(1)

    if OUT_DB.exists():
        OUT_DB.unlink()

    conn = sqlite3.connect(str(OUT_DB))
    cur = conn.cursor()

    cur.executescript(
        f"""
        PRAGMA journal_mode = OFF;
        PRAGMA synchronous = OFF;
        PRAGMA page_size = 4096;

        CREATE TABLE meta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );

        CREATE TABLE hadiths (
            rowid INTEGER PRIMARY KEY,
            book_id INTEGER NOT NULL,
            chapter_id INTEGER NOT NULL,
            hadith_id INTEGER NOT NULL
        );

        CREATE INDEX idx_hadiths_book_id ON hadiths(book_id, hadith_id);
        CREATE INDEX idx_hadiths_book_chapter ON hadiths(book_id, chapter_id, hadith_id);
        CREATE INDEX idx_hadiths_number ON hadiths(hadith_id);

        CREATE VIRTUAL TABLE hadiths_fts USING fts5(
            arabic_norm,
            english_norm,
            content='',
            tokenize='unicode61 remove_diacritics 2'
        );

        CREATE TABLE synonyms (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            lang TEXT NOT NULL,
            group_id INTEGER NOT NULL,
            term TEXT NOT NULL
        );
        CREATE INDEX idx_synonyms_lang_term ON synonyms(lang, term);
        CREATE INDEX idx_synonyms_lang_group ON synonyms(lang, group_id);
        """
    )

    total_hadiths = 0
    meta_rows = []
    fts_rows = []
    rowid = 1

    for book_file in book_files:
        with gzip.open(book_file, "rt", encoding="utf-8") as fh:
            data = json.load(fh)

        book_id = int(data["id"])
        for h in data.get("hadiths", []):
            h_id = int(h.get("id", 0))
            chapter_id = int(h.get("chapterId", 0))
            arabic = h.get("arabic") or ""
            en = h.get("english") or {}
            en_combined = f"{en.get('narrator') or ''} {en.get('text') or ''}".strip()

            ar_norm = normalize_arabic(arabic)
            en_norm = normalize_english(en_combined)

            meta_rows.append((rowid, book_id, chapter_id, h_id))
            fts_rows.append((rowid, ar_norm, en_norm))
            rowid += 1
            total_hadiths += 1

    cur.executemany(
        """
        INSERT INTO hadiths (rowid, book_id, chapter_id, hadith_id)
        VALUES (?, ?, ?, ?)
        """,
        meta_rows,
    )

    cur.executemany(
        """
        INSERT INTO hadiths_fts (rowid, arabic_norm, english_norm)
        VALUES (?, ?, ?)
        """,
        fts_rows,
    )

    # Populate offline synonym groups
    syn_rows = []
    for gid, group in enumerate(ARABIC_SYNONYM_GROUPS, start=1):
        seen = set()
        for term in group:
            norm = normalize_arabic(term)
            if norm and norm not in seen:
                seen.add(norm)
                syn_rows.append(("ar", gid, norm))
    for gid, group in enumerate(ENGLISH_SYNONYM_GROUPS, start=1):
        seen = set()
        for term in group:
            norm = normalize_english(term)
            if norm and norm not in seen:
                seen.add(norm)
                syn_rows.append(("en", gid, norm))

    cur.executemany(
        "INSERT INTO synonyms (lang, group_id, term) VALUES (?, ?, ?)",
        syn_rows,
    )

    cur.execute(
        "INSERT INTO meta (key, value) VALUES (?, ?)",
        ("schema_version", str(SCHEMA_VERSION)),
    )
    cur.execute(
        "INSERT INTO meta (key, value) VALUES (?, ?)",
        ("total_hadiths", str(total_hadiths)),
    )

    conn.commit()

    # Run quick benchmark queries before optimizing/closing
    t0 = time.time()
    r1 = cur.execute(
        """
        SELECT h.book_id, h.chapter_id, h.hadith_id, bm25(hadiths_fts) AS rank
        FROM hadiths_fts
        JOIN hadiths h ON h.rowid = hadiths_fts.rowid
        WHERE hadiths_fts MATCH 'arabic_norm : "الاعمال"'
        ORDER BY rank
        LIMIT 20
        """
    ).fetchall()
    t1 = time.time()

    r2 = cur.execute(
        """
        SELECT h.book_id, h.chapter_id, h.hadith_id, bm25(hadiths_fts) AS rank
        FROM hadiths_fts
        JOIN hadiths h ON h.rowid = hadiths_fts.rowid
        WHERE hadiths_fts MATCH 'arabic_norm : "انما" "الاعمال"'
        ORDER BY rank
        LIMIT 20
        """
    ).fetchall()
    t2 = time.time()

    r3 = cur.execute(
        """
        SELECT h.book_id, h.chapter_id, h.hadith_id, bm25(hadiths_fts) AS rank
        FROM hadiths_fts
        JOIN hadiths h ON h.rowid = hadiths_fts.rowid
        WHERE hadiths_fts MATCH 'english_norm : intentions'
        ORDER BY rank
        LIMIT 20
        """
    ).fetchall()
    t3 = time.time()

    cur.execute("INSERT INTO hadiths_fts(hadiths_fts) VALUES('optimize')")
    conn.commit()
    cur.execute("VACUUM")
    conn.close()

    # Compress with maximum gzip level for app asset bundle
    with open(OUT_DB, "rb") as f_in, gzip.open(OUT_DB_GZ, "wb", compresslevel=9) as f_out:
        f_out.writelines(f_in)

    raw_mb = OUT_DB.stat().st_size / (1024 * 1024)
    gz_mb = OUT_DB_GZ.stat().st_size / (1024 * 1024)

    # Keep only the compressed asset in assets/database/
    OUT_DB.unlink()

    elapsed = time.time() - start
    print(f"Built {OUT_DB_GZ.name} in {elapsed:.2f}s")
    print(f"Total books: {len(book_files)} | Total hadiths: {total_hadiths}")
    print(f"Raw DB size: {raw_mb:.2f} MB | Gzipped asset size: {gz_mb:.2f} MB")
    print(f"Query 'الاعمال': {len(r1)} rows in {(t1 - t0) * 1000:.2f} ms")
    print(f"Query 'انما الاعمال': {len(r2)} rows in {(t2 - t1) * 1000:.2f} ms")
    print(f"Query 'intentions': {len(r3)} rows in {(t3 - t2) * 1000:.2f} ms")


if __name__ == "__main__":
    build_database()
