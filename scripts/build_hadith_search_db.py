#!/usr/bin/env python3
"""
Builds the unified 100% SQLite + FTS4 database (SCHEMA_VERSION = 3) for Hadith Encyclopedia
from the legacy source assets and writes it as assets/database/hadith_search.db.gz.

Why FTS4 instead of FTS5?
- Android OEM SQLite builds (e.g. Xiaomi HyperOS / Android 16) do not ship FTS5.
- FTS4 IS compiled into 100% of Android (API 11+) and iOS SQLite builds.

Unified schema (SCHEMA_VERSION = 3):
- `meta`: schema_version & summary counts
- `authors`: 14 scholars with historically accurate bilingual biographies
- `books`: 15 books with complete Arabic & English titles and descriptions
- `chapters`: 584 chapters with pre-computed counts & hadith ranges
- `babs`: 14,164 sub-chapters (Arabic & English)
- `hadiths`: 46,414 hadiths with embedded `bab_id`, `grade_code`, `scholar_code`, `grade_category`
- `hadiths_fts`: contentless FTS4 index on normalized Arabic & English text
- `synonyms`: Arabic & English concept expansion groups
- `topics` & `hadith_topics`: 12 curated thematic topics (strictly Sahih/Hasan hadiths)
- `gharib_words`: classical Gharib al-Hadith lexicon verified against the corpus
"""

import gzip
import json
import re
import sqlite3
import sys
import time
from pathlib import Path

from hadith_scholarly_seed import (
    AR_DESC_FALLBACKS,
    AUTHORS_SEED,
    BOOK_LOCALIZED_META,
    GHARIB_WORDS_SEED,
    TOPICS_SEED,
)

ROOT = Path(__file__).resolve().parent.parent
DB_DIR = ROOT / "assets" / "database"
BOOKS_DIR = DB_DIR / "books"
BABS_PATH = DB_DIR / "hadith_babs.json.gz"
GRADES_PATH = DB_DIR / "hadith_grades.json.gz"
AUTHORS_PATH = DB_DIR / "authers.json"
INTL_AR_PATH = ROOT / "lib" / "config" / "local" / "intl_ar.arb"
OUT_DB = DB_DIR / "hadith_search.db"
OUT_DB_GZ = DB_DIR / "hadith_search.db.gz"

SCHEMA_VERSION = 3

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

# Priority weight per book for ranking curated thematic topics
BOOK_TOPIC_PRIORITY = {
    10: 100,  # Nawawi 40
    15: 95,   # Qudsi 40
    9: 88,    # Riyad as-Salihin
    1: 82,    # Bukhari
    2: 80,    # Muslim
    12: 72,   # Bulugh al-Maram
    3: 65,    # Abu Dawud
    4: 64,    # Tirmidhi
    5: 62,    # Nasai
    6: 58,    # Ibn Majah
}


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


def grade_category_for_code(code: str | None) -> int:
    if code in ("S", "AG", "HS", "SG"):
        return 1  # sahih
    if code in ("H", "HG"):
        return 2  # hasan
    if code in ("D", "DJ"):
        return 3  # daif
    if code == "M":
        return 4  # mawdu
    return 0  # other / none


def extract_embedded_grade(book_id: int, arabic_text: str) -> tuple[str | None, str | None, int]:
    """Mirrors HadithGradeService._extractEmbeddedGrade for offline SQLite precomputation."""
    if not arabic_text:
        return (None, None, 0)
    norm = STRIP_CHARS_RE.sub("", arabic_text)
    norm = (
        norm.replace("ٱ", "ا")
        .replace("أ", "ا")
        .replace("إ", "ا")
        .replace("آ", "ا")
    )
    if "متفق عليه" in norm or "رواه البخاري ومسلم" in norm:
        return ("AG", "agreed", 1)
    if "رواه البخاري" in norm:
        return ("S", "bukhari", 1)
    if "رواه مسلم" in norm:
        return ("S", "muslim", 1)

    if book_id == 4:
        scholar = "tirmidhi"
    elif book_id in (9, 10):
        scholar = "nawawi"
    elif book_id == 12:
        scholar = "ibnhajar"
    else:
        scholar = "embedded"

    if "حديث حسن صحيح" in norm:
        return ("HS", scholar, 1)
    if "حديث صحيح" in norm or "اسناده صحيح" in norm:
        return ("S", scholar, 1)
    if "حديث حسن" in norm or "اسناده حسن" in norm:
        return ("H", scholar, 2)
    if "حديث ضعيف" in norm or "اسناده ضعيف" in norm:
        return ("D", scholar, 3)
    return (None, None, 0)


def resolve_arb_desc_key(book_id: int, raw_desc_key: str) -> str:
    if book_id == 10 and raw_desc_key == "nawawiBookDescription":
        return "nawawi40BookDescription"
    return raw_desc_key


def build_database() -> None:
    start = time.time()
    book_files = sorted(BOOKS_DIR.glob("*.json.gz"))
    if not book_files:
        print(f"ERROR: No .json.gz files found in {BOOKS_DIR}", file=sys.stderr)
        sys.exit(1)

    intl_ar = json.loads(INTL_AR_PATH.read_text(encoding="utf-8"))
    babs_json = json.loads(gzip.open(BABS_PATH, "rt", encoding="utf-8").read())
    babs_list = babs_json.get("b", [])
    babs_map = babs_json.get("m", {})
    grades_json = json.loads(gzip.open(GRADES_PATH, "rt", encoding="utf-8").read())

    # Safety assertion: ensure zero disallowed scholars
    disallowed_scholars = {"albani", "hilali", "zubair"}
    for b_id, entries in grades_json.items():
        for h_id, pair in entries.items():
            if len(pair) >= 2 and str(pair[1]).lower() in disallowed_scholars:
                raise AssertionError(f"Disallowed scholar found: {pair[1]} in book {b_id} hadith {h_id}")

    if OUT_DB.exists():
        OUT_DB.unlink()

    conn = sqlite3.connect(str(OUT_DB))
    cur = conn.cursor()

    cur.executescript(
        """
        PRAGMA journal_mode = OFF;
        PRAGMA synchronous = OFF;
        PRAGMA page_size = 4096;

        CREATE TABLE meta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );

        CREATE TABLE authors (
            id INTEGER PRIMARY KEY,
            key TEXT NOT NULL,
            birth_hijri INTEGER NOT NULL,
            death_hijri INTEGER NOT NULL,
            name_ar TEXT NOT NULL,
            name_en TEXT NOT NULL,
            bio_ar TEXT NOT NULL,
            bio_en TEXT NOT NULL
        );

        CREATE TABLE books (
            id INTEGER PRIMARY KEY,
            auther_id INTEGER NOT NULL,
            length INTEGER NOT NULL,
            name TEXT NOT NULL,
            name_ar TEXT NOT NULL,
            name_en TEXT NOT NULL,
            description_ar TEXT NOT NULL,
            description_en TEXT NOT NULL
        );

        CREATE TABLE chapters (
            book_id INTEGER NOT NULL,
            id INTEGER NOT NULL,
            arabic TEXT NOT NULL,
            english TEXT NOT NULL,
            hadith_count INTEGER NOT NULL DEFAULT 0,
            first_hadith_id INTEGER NOT NULL DEFAULT 0,
            last_hadith_id INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (book_id, id)
        );

        CREATE TABLE babs (
            id INTEGER PRIMARY KEY,
            arabic TEXT NOT NULL,
            english TEXT NOT NULL
        );

        CREATE TABLE hadiths (
            rowid INTEGER PRIMARY KEY,
            book_id INTEGER NOT NULL,
            chapter_id INTEGER NOT NULL,
            hadith_id INTEGER NOT NULL,
            bab_id INTEGER,
            grade_code TEXT,
            scholar_code TEXT,
            grade_category INTEGER NOT NULL DEFAULT 0,
            arabic TEXT NOT NULL,
            english_narrator TEXT NOT NULL,
            english_text TEXT NOT NULL
        );

        CREATE INDEX idx_hadiths_book_id ON hadiths(book_id, hadith_id);
        CREATE INDEX idx_hadiths_book_chapter ON hadiths(book_id, chapter_id, hadith_id);
        CREATE INDEX idx_hadiths_number ON hadiths(hadith_id);
        CREATE INDEX idx_hadiths_grade ON hadiths(grade_category, book_id);

        CREATE VIRTUAL TABLE hadiths_fts USING fts4(
            arabic_norm,
            english_norm,
            content="",
            tokenize=unicode61
        );

        CREATE TABLE synonyms (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            lang TEXT NOT NULL,
            group_id INTEGER NOT NULL,
            term TEXT NOT NULL
        );
        CREATE INDEX idx_synonyms_lang_term ON synonyms(lang, term);
        CREATE INDEX idx_synonyms_lang_group ON synonyms(lang, group_id);

        CREATE TABLE topics (
            id INTEGER PRIMARY KEY,
            slug TEXT NOT NULL,
            icon TEXT NOT NULL,
            title_ar TEXT NOT NULL,
            title_en TEXT NOT NULL,
            subtitle_ar TEXT NOT NULL,
            subtitle_en TEXT NOT NULL,
            sort_order INTEGER NOT NULL
        );

        CREATE TABLE hadith_topics (
            topic_id INTEGER NOT NULL,
            book_id INTEGER NOT NULL,
            hadith_id INTEGER NOT NULL,
            rank_score INTEGER NOT NULL,
            PRIMARY KEY (topic_id, book_id, hadith_id)
        );
        CREATE INDEX idx_hadith_topics_topic ON hadith_topics(topic_id, rank_score DESC);

        CREATE TABLE gharib_words (
            word_norm TEXT PRIMARY KEY,
            display_word TEXT NOT NULL,
            meaning_ar TEXT NOT NULL,
            meaning_en TEXT NOT NULL
        );
        """
    )

    # 1. Insert authors (preserving authentic Zirikli Arabic bios for Bukhari & Nawawi)
    author_rows = []
    for a in AUTHORS_SEED:
        bio_ar = a["bio_ar"]
        if not bio_ar:
            if a["id"] == 1:
                bio_ar = intl_ar.get("bukhariDescription", "")
            elif a["id"] == 9:
                bio_ar = intl_ar.get("alnawawiDescription", "")
        assert bio_ar.strip(), f"Empty bio_ar for author {a['id']}"
        assert a["bio_en"].strip(), f"Empty bio_en for author {a['id']}"
        author_rows.append(
            (
                a["id"],
                a["key"],
                int(a["birth"]),
                int(a["death"]),
                a["name_ar"],
                a["name_en"],
                bio_ar.strip(),
                a["bio_en"].strip(),
            )
        )
    cur.executemany(
        """
        INSERT INTO authors (id, key, birth_hijri, death_hijri, name_ar, name_en, bio_ar, bio_en)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """,
        author_rows,
    )

    # 2. Insert babs (0-indexed to match hadith_babs.json.gz['m'] indices directly)
    bab_rows = []
    for idx, pair in enumerate(babs_list):
        ar = str(pair[0]) if isinstance(pair, list) and len(pair) >= 1 else ""
        en = str(pair[1]) if isinstance(pair, list) and len(pair) >= 2 else ""
        bab_rows.append((idx, ar, en))
    cur.executemany("INSERT INTO babs (id, arabic, english) VALUES (?, ?, ?)", bab_rows)

    # 3. Prepare topic normalized keyword lists
    topic_defs = []
    topic_candidates: dict[int, list[tuple[int, int, int]]] = {t["id"]: [] for t in TOPICS_SEED}
    for order, t in enumerate(TOPICS_SEED, start=1):
        norm_kws = [normalize_arabic(kw) for kw in t["keywords"] if normalize_arabic(kw)]
        topic_defs.append((t["id"], norm_kws))

    # 4. Prepare corpus token set for gharib verification
    corpus_tokens: set[str] = set()

    # 5. Load books, chapters, hadiths, FTS4, grades, babs
    book_rows = []
    chapter_rows = []
    hadith_rows = []
    fts_rows = []
    chapter_stats: dict[tuple[int, int], list[int]] = {}  # (book_id, chapter_id) -> [count, first, last]
    chapter_titles_norm: dict[tuple[int, int], str] = {}
    rowid = 1
    total_hadiths = 0
    total_graded = 0
    total_with_bab = 0

    for book_file in book_files:
        with gzip.open(book_file, "rt", encoding="utf-8") as fh:
            data = json.load(fh)

        book_id = int(data["id"])
        meta = data.get("metadata") or {}
        localized = BOOK_LOCALIZED_META[book_id]
        raw_desc_key = resolve_arb_desc_key(book_id, str(meta.get("description") or ""))
        desc_ar = str(intl_ar.get(raw_desc_key) or "").strip()
        if not desc_ar:
            desc_ar = AR_DESC_FALLBACKS.get(book_id, "")
        desc_en = localized["desc_en"].strip()
        assert desc_ar, f"Missing Arabic description for book {book_id}"
        assert "will add soon" not in desc_en.lower(), f"Placeholder found in book {book_id}"

        book_rows.append(
            (
                book_id,
                int(meta.get("autherId", 0)),
                int(meta.get("length", len(data.get("hadiths", [])))),
                str(meta.get("name") or ""),
                localized["name_ar"],
                localized["name_en"],
                desc_ar,
                desc_en,
            )
        )

        for ch in data.get("chapters", []):
            ch_book_id = int(ch.get("bookId", book_id))
            ch_id = int(ch.get("id", 0))
            ch_ar = str(ch.get("arabic") or "")
            ch_en = str(ch.get("english") or "")
            chapter_titles_norm[(ch_book_id, ch_id)] = normalize_arabic(ch_ar)
            chapter_rows.append((ch_book_id, ch_id, ch_ar, ch_en))

        book_babs_map = babs_map.get(str(book_id), {})
        book_grades_map = grades_json.get(str(book_id), {})

        for h in data.get("hadiths", []):
            h_id = int(h.get("idInBook") or h.get("id") or 0)
            chapter_id = int(h.get("chapterId", 0))
            arabic = str(h.get("arabic") or "")
            en = h.get("english") or {}
            en_narrator = str(en.get("narrator") or "")
            en_text = str(en.get("text") or "")
            en_combined = f"{en_narrator} {en_text}".strip()

            # Bab lookup
            bab_idx_raw = book_babs_map.get(str(h_id))
            bab_id = int(bab_idx_raw) if bab_idx_raw is not None and 0 <= int(bab_idx_raw) < len(bab_rows) else None
            if bab_id is not None:
                total_with_bab += 1

            # Scholarly grade lookup (Bukhari/Muslim -> offline Sunan scholars -> embedded rulings)
            grade_code: str | None = None
            scholar_code: str | None = None
            grade_cat = 0
            if book_id == 1:
                grade_code, scholar_code, grade_cat = "S", "bukhari", 1
            elif book_id == 2:
                grade_code, scholar_code, grade_cat = "S", "muslim", 1
            else:
                pair = book_grades_map.get(str(h_id))
                if pair and len(pair) >= 2:
                    grade_code = str(pair[0])
                    scholar_code = str(pair[1])
                    grade_cat = grade_category_for_code(grade_code)
                else:
                    grade_code, scholar_code, grade_cat = extract_embedded_grade(book_id, arabic)

            if grade_code is not None:
                total_graded += 1

            ar_norm = normalize_arabic(arabic)
            en_norm = normalize_english(en_combined)

            # Collect distinct tokens (raw & without leading ال) for Gharib verification
            for tok in ar_norm.split():
                if len(tok) >= 3:
                    corpus_tokens.add(tok)
                    if tok.startswith("ال") and len(tok) >= 5:
                        corpus_tokens.add(tok[2:])

            # Track chapter stats
            key = (book_id, chapter_id)
            st = chapter_stats.get(key)
            if st is None:
                chapter_stats[key] = [1, h_id, h_id]
            else:
                st[0] += 1
                if h_id < st[1]:
                    st[1] = h_id
                if h_id > st[2]:
                    st[2] = h_id

            # Match verified Sahih/Hasan hadiths to thematic topics
            if grade_cat in (1, 2) and 50 <= len(arabic) <= 1400:
                ch_norm = chapter_titles_norm.get(key, "")
                b_prio = BOOK_TOPIC_PRIORITY.get(book_id, 40)
                length_bonus = 12 if 90 <= len(arabic) <= 650 else 0
                grade_bonus = 15 if grade_cat == 1 else 6
                for topic_id, norm_kws in topic_defs:
                    score = 0
                    for kw in norm_kws:
                        if kw in ch_norm:
                            score += 22
                        elif f" {kw} " in f" {ar_norm} ":
                            score += 10
                    if score >= 10:
                        total_score = score + b_prio + length_bonus + grade_bonus
                        topic_candidates[topic_id].append((total_score, book_id, h_id))

            hadith_rows.append(
                (
                    rowid,
                    book_id,
                    chapter_id,
                    h_id,
                    bab_id,
                    grade_code,
                    scholar_code,
                    grade_cat,
                    arabic,
                    en_narrator,
                    en_text,
                )
            )
            fts_rows.append((rowid, ar_norm, en_norm))
            rowid += 1
            total_hadiths += 1

    # Enrich chapter rows with precomputed stats
    enriched_chapters = []
    for ch_book_id, ch_id, ch_ar, ch_en in chapter_rows:
        st = chapter_stats.get((ch_book_id, ch_id), [0, 0, 0])
        enriched_chapters.append((ch_book_id, ch_id, ch_ar, ch_en, st[0], st[1], st[2]))

    cur.executemany(
        """
        INSERT INTO books (id, auther_id, length, name, name_ar, name_en, description_ar, description_en)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """,
        book_rows,
    )
    cur.executemany(
        """
        INSERT INTO chapters (book_id, id, arabic, english, hadith_count, first_hadith_id, last_hadith_id)
        VALUES (?, ?, ?, ?, ?, ?, ?)
        """,
        enriched_chapters,
    )
    cur.executemany(
        """
        INSERT INTO hadiths (
            rowid, book_id, chapter_id, hadith_id, bab_id,
            grade_code, scholar_code, grade_category,
            arabic, english_narrator, english_text
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """,
        hadith_rows,
    )
    cur.executemany(
        "INSERT INTO hadiths_fts (docid, arabic_norm, english_norm) VALUES (?, ?, ?)",
        fts_rows,
    )

    # 6. Insert synonyms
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

    # 7. Insert curated topics & top-ranked Sahih/Hasan hadith_topics (capped at 140 per topic)
    topic_rows = [
        (
            t["id"],
            t["slug"],
            t["icon"],
            t["title_ar"],
            t["title_en"],
            t["subtitle_ar"],
            t["subtitle_en"],
            idx,
        )
        for idx, t in enumerate(TOPICS_SEED, start=1)
    ]
    cur.executemany(
        """
        INSERT INTO topics (id, slug, icon, title_ar, title_en, subtitle_ar, subtitle_en, sort_order)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """,
        topic_rows,
    )

    hadith_topic_rows = []
    for topic_id, candidates in topic_candidates.items():
        candidates.sort(key=lambda x: (-x[0], x[1], x[2]))
        seen_pair = set()
        picked_for_topic = 0
        for score, b_id, h_id in candidates:
            if (b_id, h_id) in seen_pair:
                continue
            seen_pair.add((b_id, h_id))
            hadith_topic_rows.append((topic_id, b_id, h_id, score))
            picked_for_topic += 1
            if picked_for_topic >= 140:
                break
    cur.executemany(
        "INSERT INTO hadith_topics (topic_id, book_id, hadith_id, rank_score) VALUES (?, ?, ?, ?)",
        hadith_topic_rows,
    )

    # 8. Insert Gharib al-Hadith lexicon entries verified to occur in the corpus
    gharib_rows = []
    seen_gharib = set()
    for display_word, meaning_ar, meaning_en in GHARIB_WORDS_SEED:
        norm = normalize_arabic(display_word)
        if norm.startswith("ال") and len(norm) >= 5:
            norm = norm[2:]
        if not norm or norm in seen_gharib:
            continue
        if norm in corpus_tokens or f"ال{norm}" in corpus_tokens:
            seen_gharib.add(norm)
            gharib_rows.append((norm, display_word, meaning_ar, meaning_en))
    cur.executemany(
        "INSERT INTO gharib_words (word_norm, display_word, meaning_ar, meaning_en) VALUES (?, ?, ?, ?)",
        gharib_rows,
    )

    # 9. Insert meta
    meta_rows = [
        ("schema_version", str(SCHEMA_VERSION)),
        ("total_books", str(len(book_rows))),
        ("total_authors", str(len(author_rows))),
        ("total_chapters", str(len(enriched_chapters))),
        ("total_babs", str(len(bab_rows))),
        ("total_hadiths", str(total_hadiths)),
        ("total_grades", str(total_graded)),
        ("total_topics", str(len(topic_rows))),
        ("total_topic_links", str(len(hadith_topic_rows))),
        ("total_gharib", str(len(gharib_rows))),
    ]
    cur.executemany("INSERT INTO meta (key, value) VALUES (?, ?)", meta_rows)

    conn.commit()
    cur.execute("INSERT INTO hadiths_fts(hadiths_fts) VALUES('optimize')")
    conn.commit()
    cur.execute("VACUUM")

    # Quick benchmarks
    t0 = time.time()
    r1 = cur.execute(
        """
        SELECT h.book_id, h.hadith_id, h.grade_category
        FROM hadiths_fts
        JOIN hadiths h ON h.rowid = hadiths_fts.docid
        WHERE hadiths_fts MATCH ? AND h.grade_category IN (1, 2)
        LIMIT 20
        """,
        ("arabic_norm:الاعمال*",),
    ).fetchall()
    t1 = time.time()

    r2 = cur.execute(
        """
        SELECT h.hadith_id, b.arabic
        FROM hadiths h
        LEFT JOIN babs b ON b.id = h.bab_id
        WHERE h.book_id = 1 AND h.hadith_id = 1
        """
    ).fetchall()
    t2 = time.time()

    conn.close()

    with open(OUT_DB, "rb") as f_in, gzip.open(OUT_DB_GZ, "wb", compresslevel=9) as f_out:
        f_out.writelines(f_in)

    raw_mb = OUT_DB.stat().st_size / (1024 * 1024)
    gz_mb = OUT_DB_GZ.stat().st_size / (1024 * 1024)
    OUT_DB.unlink()

    elapsed = time.time() - start
    print(f"Built {OUT_DB_GZ.name} (schema v{SCHEMA_VERSION}, FTS4) in {elapsed:.2f}s")
    print(
        f"Books: {len(book_rows)} | Authors: {len(author_rows)} | Chapters: {len(enriched_chapters)} | "
        f"Babs: {len(bab_rows)} | Hadiths: {total_hadiths}"
    )
    print(
        f"Graded: {total_graded} | With Bab: {total_with_bab} | "
        f"Topics: {len(topic_rows)} ({len(hadith_topic_rows)} links) | Gharib verified: {len(gharib_rows)}"
    )
    print(f"Raw DB size: {raw_mb:.2f} MB | Gzipped asset size: {gz_mb:.2f} MB")
    print(f"FTS4 authentic 'الاعمال': {len(r1)} rows in {(t1 - t0) * 1000:.2f} ms")
    print(f"Single hadith + bab join: {len(r2)} rows in {(t2 - t1) * 1000:.2f} ms")
    print("Topic distribution:", {t_id: len([x for x in hadith_topic_rows if x[0] == t_id]) for t_id in range(1, len(topic_rows) + 1)})


if __name__ == "__main__":
    build_database()
