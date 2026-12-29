---
description: Mandatory rule to keep APP_FEATURES.md synchronized whenever any feature is added, modified, or removed in the Hadith Encyclopedia app.
trigger: always_on
---

# Living Features Catalog Sync Rule (`APP_FEATURES.md`)

- **Single Source of Truth:** `APP_FEATURES.md` at the root of `d:\Projects\Mobile\hadith_encapsulation` tracks **every** real feature in the app for Instagram Reels production and promotional planning.
- **Mandatory Update on Every Feature Change:** Whenever you add a new feature, meaningfully modify an existing feature (such as numbers, templates, limits, or UI flows), or remove a feature from this project, you MUST update `APP_FEATURES.md` in the **same turn**:
  1. Update the verified stats table if any count changed.
  2. Add, update, or remove the feature in the **Reels Checklist** (`[ ]` status kept intact for untouched items).
  3. Add, update, or remove the detailed feature description and Reel hook idea.
  4. Append a dated entry under **سجل التحديثات (Changelog)**.
- **Strict Accuracy:** Never list planned or removed features as active. Verify counts and names from the actual source code before writing.
- **Arabic RTL Format:** Always keep `APP_FEATURES.md` wrapped inside `<div dir="rtl">` ... `</div>` with blank lines after opening and before closing.
