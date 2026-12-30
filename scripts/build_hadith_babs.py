#!/usr/bin/env python3
"""Build compact offline hadith sub-chapter (Bab / الباب) database.

Fetches Arabic & English sub-chapter titles from sunnah.com for all 9 books
in the encyclopedia that contain sub-babs:
  1  bukhari         (1..97)
  2  muslim          (1..56, 57 -> introduction)
  3  abudawud        (1..43)
  4  tirmidhi        (1..49)
  5  nasai           (1..51)
  6  ibnmajah        (1..37, 38 -> introduction)
  9  riyadussalihin  (1..19, 20 -> introduction)
  12 bulugh          (1..16)
  13 adab            (1..57)

Note: Shamail Muhammadiyah (11) already stores `باب ...` at chapter level.
Muwatta (7), Musnad Ahmad (8), Darimi (14), Nawawi 40 (10), and Qudsi 40 (15)
do not have sub-bab divisions in the source dataset.

Output: assets/database/hadith_babs.json.gz
Schema:
  {
    "b": [[ar, en], ...],
    "m": { "<bookId>": { "<hadithId>": babIndex, ... }, ... }
  }
"""

from __future__ import annotations

import gzip
import html as hlib
import json
import re
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from typing import Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
BOOKS_DIR = ROOT / "assets" / "database" / "books"
OUT_PATH = ROOT / "assets" / "database" / "hadith_babs.json.gz"

BOOKS_CONFIG: List[Tuple[int, str, str, Dict[int, str]]] = [
    (1, "bukhari.json.gz", "bukhari", {}),
    (2, "muslim.json.gz", "muslim", {57: "introduction"}),
    (3, "abudawud.json.gz", "abudawud", {}),
    (4, "tirmidhi.json.gz", "tirmidhi", {}),
    (5, "nasai.json.gz", "nasai", {}),
    (6, "ibnmajah.json.gz", "ibnmajah", {38: "introduction"}),
    (9, "riyad_assalihin.json.gz", "riyadussalihin", {20: "introduction"}),
    (12, "bulugh_almaram.json.gz", "bulugh", {}),
    (13, "aladab_almufrad.json.gz", "adab", {}),
]

TASHKEEL_RE = re.compile(r"[\u0610-\u061A\u0640\u064B-\u065F\u0670\u06D6-\u06ED\u200B-\u200F\u202A-\u202E\u2066-\u2069\ufeff]")
NON_AR_RE = re.compile(r"[^\u0621-\u063A\u0641-\u064A0-9\s]")
TAGS_RE = re.compile(r"<[^>]+>")
WS_RE = re.compile(r"\s+")
DIR_MARKS_RE = re.compile(r"[\u200b-\u200f\u202a-\u202e\u2066-\u2069\ufeff]")
LEADING_DASH_RE = re.compile(r"^[\-\–\—\•\*\s]+")
INT_RE = re.compile(r"(\d+)")

# Match chapter headings and actual hadith containers in exact document order.
TOKEN_RE = re.compile(
    r'<div\s+class="?englishchapter"?>\s*(.*?)\s*</div>'
    r'|<div\s+class="arabicchapter[^"]*">\s*(.*?)\s*</div>'
    r'|<div\s+class="actualHadithContainer[^"]*"[^>]*>',
    re.S | re.I,
)
REF_RE = re.compile(r'<div\s+class="hadith_reference_sticky"[^>]*>\s*(.*?)\s*</div>', re.S | re.I)
AR_TEXT_RE = re.compile(r'<div\s+class="arabic_hadith_full[^"]*"[^>]*>(.*?)</div>', re.S | re.I)


def clean_bab(raw: str) -> str:
    txt = hlib.unescape(TAGS_RE.sub(" ", raw))
    txt = DIR_MARKS_RE.sub("", txt)
    txt = WS_RE.sub(" ", txt).strip()
    txt = LEADING_DASH_RE.sub("", txt).strip()
    return txt


def norm_ar(raw: str) -> str:
    txt = hlib.unescape(TAGS_RE.sub(" ", raw))
    txt = TASHKEEL_RE.sub("", txt)
    txt = (
        txt.replace("ٱ", "ا")
        .replace("أ", "ا")
        .replace("إ", "ا")
        .replace("آ", "ا")
        .replace("ى", "ي")
        .replace("ة", "ه")
    )
    txt = NON_AR_RE.sub(" ", txt)
    return WS_RE.sub(" ", txt).strip()


def fetch_url(url: str, retries: int = 3) -> str:
    headers = {
        "User-Agent": (
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
            "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36"
        ),
        "Accept-Language": "ar,en;q=0.9",
    }
    last_err: Optional[Exception] = None
    for attempt in range(retries):
        try:
            req = urllib.request.Request(url, headers=headers)
            with urllib.request.urlopen(req, timeout=30) as resp:
                return resp.read().decode("utf-8", errors="ignore")
        except urllib.error.HTTPError as e:
            last_err = e
            if e.code == 404:
                return ""
            wait = 2.0 * (attempt + 1) if e.code in (429, 500, 502, 503, 504) else 1.0
            time.sleep(wait)
        except Exception as e:
            last_err = e
            time.sleep(1.5 * (attempt + 1))
    raise RuntimeError(f"Failed fetching {url}: {last_err}")


def parse_chapter_html(html: str) -> List[Tuple[str, str, str, str]]:
    """Returns list of (ref_str, norm_arabic_text, bab_ar, bab_en) in document order."""
    if not html:
        return []
    matches = list(TOKEN_RE.finditer(html))
    cur_en = ""
    cur_ar = ""
    items: List[Tuple[str, str, str, str]] = []

    for idx, m in enumerate(matches):
        en_raw, ar_raw = m.group(1), m.group(2)
        if en_raw is not None:
            cur_en = clean_bab(en_raw)
        elif ar_raw is not None:
            cur_ar = clean_bab(ar_raw)
        else:
            start = m.end()
            end = matches[idx + 1].start() if idx + 1 < len(matches) else len(html)
            block = html[start:end]
            ref_m = REF_RE.search(block)
            ar_m = AR_TEXT_RE.search(block)
            ref_txt = clean_bab(ref_m.group(1)) if ref_m else ""
            ar_norm = norm_ar(ar_m.group(1)) if ar_m else ""
            items.append((ref_txt, ar_norm, cur_ar, cur_en))
    return items


def extract_ref_int(ref: str) -> Optional[int]:
    # e.g. "Sahih al-Bukhari 39" -> 39, "Sahih Muslim 8 a" -> 8
    m = INT_RE.search(ref)
    if not m:
        return None
    # Use the last number before optional trailing letter (avoid "Book 2")
    nums = INT_RE.findall(ref)
    return int(nums[-1]) if nums else None


def jaccard_sim(a_words: set[str], b_words: set[str]) -> float:
    if not a_words or not b_words:
        return 0.0
    inter = len(a_words & b_words)
    if inter == 0:
        return 0.0
    return inter / len(a_words | b_words)


def align_chapter(
    local_hadiths: List[dict],
    sunnah_items: List[Tuple[str, str, str, str]],
) -> Dict[int, Tuple[str, str]]:
    """Align local chapter hadiths to (bab_ar, bab_en) pairs accurately."""
    assigned: Dict[int, Tuple[str, str]] = {}
    if not local_hadiths or not sunnah_items:
        return assigned

    # Fast exact path: counts match 1-to-1
    if len(local_hadiths) == len(sunnah_items):
        for lh, (_, _, bab_ar, bab_en) in zip(local_hadiths, sunnah_items):
            if bab_ar or bab_en:
                assigned[lh["id"]] = (bab_ar, bab_en)
        return assigned

    # Precompute normalized text and words
    n_loc = len(local_hadiths)
    n_sun = len(sunnah_items)
    sun_used = [False] * n_sun
    sun_words = [set(it[1].split()) for it in sunnah_items]
    sun_ref_nums = [extract_ref_int(it[0]) for it in sunnah_items]

    loc_norm = [norm_ar(lh.get("arabic", "")) for lh in local_hadiths]
    loc_words = [set(t.split()) for t in loc_norm]

    # Map ref int -> unique sunnah index
    ref_counts: Dict[int, int] = {}
    ref_idx: Dict[int, int] = {}
    for s_i, rn in enumerate(sun_ref_nums):
        if rn is not None:
            ref_counts[rn] = ref_counts.get(rn, 0) + 1
            ref_idx[rn] = s_i

    # Pass 1: exact normalized 40-char prefix or 30-char middle slice
    for l_i, lh in enumerate(local_hadiths):
        ln = loc_norm[l_i]
        if len(ln) < 20:
            continue
        p40 = ln[:40]
        mid = ln[len(ln) // 3 : len(ln) // 3 + 30] if len(ln) >= 90 else ""
        for s_i in range(n_sun):
            if sun_used[s_i]:
                continue
            sn = sunnah_items[s_i][1]
            if not sn:
                continue
            if (len(p40) >= 25 and sn.startswith(p40)) or (len(mid) >= 25 and mid in sn):
                sun_used[s_i] = True
                bab_ar, bab_en = sunnah_items[s_i][2], sunnah_items[s_i][3]
                if bab_ar or bab_en:
                    assigned[lh["id"]] = (bab_ar, bab_en)
                break

    # Pass 2: unique integer reference match
    for l_i, lh in enumerate(local_hadiths):
        hid = lh["id"]
        if hid in assigned:
            continue
        if ref_counts.get(hid) == 1:
            s_i = ref_idx[hid]
            if not sun_used[s_i]:
                sun_used[s_i] = True
                bab_ar, bab_en = sunnah_items[s_i][2], sunnah_items[s_i][3]
                if bab_ar or bab_en:
                    assigned[hid] = (bab_ar, bab_en)

    # Pass 3: Jaccard word overlap >= 0.45 within +-10 window around proportional index
    for l_i, lh in enumerate(local_hadiths):
        hid = lh["id"]
        if hid in assigned:
            continue
        lw = loc_words[l_i]
        if not lw:
            continue
        center = int(round(l_i * (n_sun / max(n_loc, 1))))
        lo = max(0, center - 12)
        hi = min(n_sun, center + 13)
        best_score = 0.0
        best_si = -1
        for s_i in range(lo, hi):
            if sun_used[s_i]:
                continue
            score = jaccard_sim(lw, sun_words[s_i])
            if score > best_score:
                best_score = score
                best_si = s_i
        if best_si >= 0 and best_score >= 0.45:
            sun_used[best_si] = True
            bab_ar, bab_en = sunnah_items[best_si][2], sunnah_items[best_si][3]
            if bab_ar or bab_en:
                assigned[hid] = (bab_ar, bab_en)

    # Pass 4: identical-neighbor fill (only when both neighbors share the exact same bab)
    for l_i, lh in enumerate(local_hadiths):
        hid = lh["id"]
        if hid in assigned:
            continue
        left_bab = None
        for j in range(l_i - 1, -1, -1):
            if local_hadiths[j]["id"] in assigned:
                left_bab = assigned[local_hadiths[j]["id"]]
                break
        right_bab = None
        for j in range(l_i + 1, n_loc):
            if local_hadiths[j]["id"] in assigned:
                right_bab = assigned[local_hadiths[j]["id"]]
                break
        if left_bab is not None and left_bab == right_bab:
            assigned[hid] = left_bab

    return assigned


def fetch_and_parse(book_id: int, ch_id: int, slug: str, ch_slug: str) -> Tuple[int, int, List[Tuple[str, str, str, str]], Optional[str]]:
    url = f"https://sunnah.com/{slug}/{ch_slug}"
    try:
        html = fetch_url(url)
        items = parse_chapter_html(html)
        return (book_id, ch_id, items, None)
    except Exception as e:
        return (book_id, ch_id, [], str(e))


def main() -> None:
    # Load local books and prepare fetch tasks
    local_books: Dict[int, Dict[int, List[dict]]] = {}
    book_totals: Dict[int, int] = {}
    tasks: List[Tuple[int, int, str, str]] = []

    for book_id, fname, slug, overrides in BOOKS_CONFIG:
        data = json.loads(gzip.open(BOOKS_DIR / fname, "rt", encoding="utf-8").read())
        by_ch: Dict[int, List[dict]] = {}
        for h in data["hadiths"]:
            by_ch.setdefault(int(h["chapterId"]), []).append(h)
        local_books[book_id] = by_ch
        book_totals[book_id] = len(data["hadiths"])
        for ch in data["chapters"]:
            cid = int(ch["id"])
            ch_slug = overrides.get(cid, str(cid))
            tasks.append((book_id, cid, slug, ch_slug))

    print(f"Fetching {len(tasks)} chapter pages from sunnah.com across {len(BOOKS_CONFIG)} books...")
    fetched: Dict[Tuple[int, int], List[Tuple[str, str, str, str]]] = {}
    failed_tasks: List[Tuple[int, int, str, str, str]] = []

    with ThreadPoolExecutor(max_workers=6) as pool:
        futs = {pool.submit(fetch_and_parse, *t): t for t in tasks}
        done = 0
        for fut in as_completed(futs):
            b_id, c_id, items, err = fut.result()
            done += 1
            if err:
                failed_tasks.append((*futs[fut], err))
            else:
                fetched[(b_id, c_id)] = items
            if done % 60 == 0 or done == len(tasks):
                print(f"  Progress: {done}/{len(tasks)} chapters fetched (failures={len(failed_tasks)})")

    if failed_tasks:
        print(f"WARNING: {len(failed_tasks)} chapters failed:")
        for b_id, c_id, slug, ch_slug, err in failed_tasks[:15]:
            print(f"  - {slug}/{ch_slug} (book={b_id}, ch={c_id}): {err}")

    bab_list: List[List[str]] = []
    bab_index: Dict[Tuple[str, str], int] = {}
    book_maps: Dict[str, Dict[str, int]] = {}
    total_matched = 0
    total_all = 0

    for book_id, fname, slug, _ in BOOKS_CONFIG:
        bmap: Dict[str, int] = {}
        by_ch = local_books[book_id]
        mismatch_chs = 0
        for cid in sorted(by_ch.keys()):
            lhs = by_ch[cid]
            s_items = fetched.get((book_id, cid), [])
            if len(lhs) != len(s_items):
                mismatch_chs += 1
            aligned = align_chapter(lhs, s_items)
            for hid, (bar, ben) in aligned.items():
                key = (bar, ben)
                if key not in bab_index:
                    bab_index[key] = len(bab_list)
                    bab_list.append([bar, ben])
                bmap[str(hid)] = bab_index[key]
        book_maps[str(book_id)] = bmap
        tot = book_totals[book_id]
        matched = len(bmap)
        pct = (matched / tot * 100.0) if tot else 0.0
        total_matched += matched
        total_all += tot
        print(
            f"  Book {book_id:2} ({slug:14}): {matched:5}/{tot:5} ({pct:5.1f}%) | "
            f"chapters={len(by_ch):2} | count_diff_chs={mismatch_chs}"
        )

    out_obj = {"b": bab_list, "m": book_maps}
    raw = json.dumps(out_obj, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    with gzip.open(OUT_PATH, "wb", compresslevel=9) as f:
        f.write(raw)

    size_kb = OUT_PATH.stat().st_size / 1024
    print(f"\nTotal matched: {total_matched}/{total_all} ({total_matched / total_all * 100:.1f}%)")
    print(f"Unique babs: {len(bab_list)}")
    print(f"Wrote {OUT_PATH} ({size_kb:.1f} KB gzipped, {len(raw) / 1024:.1f} KB raw)")

    # Sanity check: Bukhari #39 (باب الدِّينُ يُسْرٌ)
    b39_idx = book_maps.get("1", {}).get("39")
    if b39_idx is not None:
        print(f"Sanity check Bukhari #39 -> {bab_list[b39_idx]}")
        assert "يسر" in norm_ar(bab_list[b39_idx][0]), f"Unexpected Bukhari #39 bab: {bab_list[b39_idx]}"
    else:
        raise AssertionError("Bukhari #39 bab missing!")


if __name__ == "__main__":
    main()
