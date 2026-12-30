"""
Scholarly seed data for the unified Hadith Encyclopedia SQLite database (v3).

Includes:
- Historically accurate, distinct bilingual biographies for all 14 authors
  (replacing copy-pasted boilerplate and fixing errors such as Tirmidhi's primary
  work, Darimi not being one of the Six Books, and Tabrizi's death year).
- Complete scholarly English descriptions for all 15 books (eliminating every
  'will add soon..' placeholder) plus Arabic description fallback for Qudsi 40.
- 12 curated thematic topics for the Thematic Topic Explorer (populated strictly
  from verified Sahih/Hasan hadiths).
- Classical Gharib al-Hadith lexicon entries (drawn from classic references such
  as Ibn al-Athir's Al-Nihayah fi Gharib al-Hadith wal-Athar).
"""

BOOK_LOCALIZED_META = {
    1: {
        "name_ar": "صحيح البخاري",
        "name_en": "Sahih al-Bukhari",
        "desc_en": (
            "Al-Jami' al-Musnad al-Sahih al-Mukhtasar, universally known as Sahih al-Bukhari, "
            "was compiled by Imam Muhammad ibn Ismail al-Bukhari (194–256 AH). It is the most "
            "authentic book in Islam after the Noble Quran. Imam al-Bukhari selected its narrations "
            "from roughly 600,000 hadiths according to rigorous conditions of chain continuity and "
            "narrator reliability, arranging them into 97 books covering creed, worship, jurisprudence, "
            "manners, tafsir, and history."
        ),
    },
    2: {
        "name_ar": "صحيح مسلم",
        "name_en": "Sahih Muslim",
        "desc_en": (
            "Al-Musnad al-Sahih al-Mukhtasar, compiled by Imam Muslim ibn al-Hajjaj al-Naysaburi "
            "(204–261 AH), is the second most authentic collection of Prophetic traditions after Sahih "
            "al-Bukhari. It is renowned for its extraordinary structural precision: Imam Muslim gathered "
            "all parallel chains and variant wordings of each hadith in a single location without "
            "interruption, opening with a landmark introduction on the science of hadith criticism."
        ),
    },
    3: {
        "name_ar": "سنن أبي داود",
        "name_en": "Sunan Abi Dawud",
        "desc_en": (
            "Compiled by Imam Abu Dawud Sulayman ibn al-Ash'ath al-Sijistani (202–275 AH), Sunan Abi "
            "Dawud is the foremost of the Four Sunan collections specializing in legal traditions "
            "(ahadith al-ahkam). Selected from 500,000 narrations, its 5,276 entries address ritual "
            "worship, transactions, governance, jihad, and daily conduct. Mainstream Sunni scholarly "
            "gradings in this app rely on Shaykh Shu'ayb al-Arnaut and Shaykh Muhyi al-Din Abd al-Hamid."
        ),
    },
    4: {
        "name_ar": "جامع الترمذي",
        "name_en": "Jami' at-Tirmidhi",
        "desc_en": (
            "Al-Jami' al-Kabir (Sunan at-Tirmidhi), compiled by Imam Abu Isa Muhammad ibn Isa "
            "at-Tirmidhi (209–279 AH), is one of the canonical Six Books. Uniquely among them, Imam "
            "at-Tirmidhi follows each hadith with its authenticity grading, notes the juristic views "
            "of the Companions and leading schools (Abu Hanifa, Malik, al-Shafi'i, and Ahmad), and "
            "highlights related narrations under each chapter. Verified gradings here use Dr. Bashar "
            "Awad Maarouf and Shaykh Ahmad Muhammad Shakir."
        ),
    },
    5: {
        "name_ar": "سنن النسائي",
        "name_en": "Sunan an-Nasa'i",
        "desc_en": (
            "Al-Sunan al-Sughra (Al-Mujtaba), compiled by Imam Abu Abd al-Rahman Ahmad ibn Shu'ayb "
            "an-Nasa'i (215–303 AH), is famed for having the strictest narrator conditions among the "
            "Four Sunan. Derived as a carefully refined abridgment of his larger Al-Sunan al-Kubra, "
            "it covers jurisprudence, subtle defects in chains ('ilal), and ritual rulings. Gradings in "
            "this app follow the acclaimed critical edition of Allamah Abd al-Fattah Abu Ghuddah."
        ),
    },
    6: {
        "name_ar": "سنن ابن ماجه",
        "name_en": "Sunan Ibn Majah",
        "desc_en": (
            "Compiled by Imam Abu Abdullah Muhammad ibn Yazid Ibn Majah al-Qazwini (209–273 AH), Sunan "
            "Ibn Majah completes the canonical Six Books (Kutub al-Sittah). It begins with a valuable "
            "introduction on upholding the Sunnah and contains over 4,300 narrations, including unique "
            "traditions (zawa'id) not recorded in the other Five Books. Gradings here follow Shaykh "
            "Shu'ayb al-Arnaut and Muhammad Fuad Abd al-Baqi."
        ),
    },
    7: {
        "name_ar": "موطأ الإمام مالك",
        "name_en": "Muwatta Imam Malik",
        "desc_en": (
            "Compiled by the Imam of Dar al-Hijrah, Malik ibn Anas (93–179 AH), Al-Muwatta is one of "
            "the earliest surviving works of Prophetic hadith and Islamic jurisprudence. It combines "
            "Prophetic narrations with rulings of the Companions, verdicts of the Successors, and the "
            "living legal consensus of Medina ('amal ahl al-Madinah). Scholars historically hailed it "
            "as a foundational pillar upon which the later Sahih collections were built."
        ),
    },
    8: {
        "name_ar": "مسند الإمام أحمد",
        "name_en": "Musnad Imam Ahmad",
        "desc_en": (
            "Compiled by Imam Ahmad ibn Muhammad ibn Hanbal (164–241 AH), the Musnad is the largest "
            "encyclopedic hadith collection organized by Companion narrator (masanid) rather than "
            "legal topic. Starting with the Ten Promised Paradise, it preserves tens of thousands of "
            "narrations illuminating creed, jurisprudence, biography, and Prophetic virtues. This app "
            "presents a curated selection of 1,374 narrations in their original text."
        ),
    },
    9: {
        "name_ar": "رياض الصالحين",
        "name_en": "Riyad as-Salihin",
        "desc_en": (
            "Riyad as-Salihin (Meadows of the Righteous) was authored by Imam Yahya ibn Sharaf "
            "al-Nawawi (631–676 AH). It is among the most beloved and widely studied books in Muslim "
            "homes and mosques worldwide, pairing Quranic verses with authentic narrations on sincerity, "
            "repentance, patience, manners, worship, and spiritual refinement, complete with Imam "
            "al-Nawawi's own embedded source attributions."
        ),
    },
    10: {
        "name_ar": "الأربعين النووية",
        "name_en": "Al-Nawawi's Forty Hadith",
        "desc_en": (
            "Al-Arba'in al-Nawawiyah, compiled by Imam Yahya ibn Sharaf al-Nawawi (631–676 AH), gathers "
            "42 foundational Prophetic traditions encapsulating the core principles of Islam—faith, "
            "worship, ethics, jurisprudence, and spiritual sincerity. Most entries come from Sahih "
            "al-Bukhari and Sahih Muslim, making it the traditional starting point for students of "
            "hadith around the globe."
        ),
    },
    11: {
        "name_ar": "الشمائل المحمدية",
        "name_en": "Shama'il Muhammadiyyah",
        "desc_en": (
            "Al-Shama'il al-Muhammadiyah, compiled by Imam Abu Isa at-Tirmidhi (209–279 AH), is the "
            "classic masterwork portraying the noble physical features, character, dress, speech, "
            "humor, worship, eating habits, and daily life of the Prophet Muhammad ﷺ across 57 focused "
            "chapters and 402 narrations."
        ),
    },
    12: {
        "name_ar": "بلوغ المرام",
        "name_en": "Bulugh al-Maram",
        "desc_en": (
            "Bulugh al-Maram min Adillat al-Ahkam, authored by Al-Hafiz Ibn Hajar al-Asqalani "
            "(773–852 AH), is a concise treasury of legal proof-texts covering purification, prayer, "
            "zakat, fasting, hajj, commerce, marriage, penal law, and ethics. After nearly every "
            "narration, Ibn Hajar specifies its exact source and scholarly authenticity verdict."
        ),
    },
    13: {
        "name_ar": "الأدب المفرد",
        "name_en": "Al-Adab al-Mufrad",
        "desc_en": (
            "Authored by Imam Muhammad ibn Ismail al-Bukhari (194–256 AH), Al-Adab al-Mufrad is a "
            "dedicated anthology of over 1,300 narrations on Islamic etiquette, honoring parents, "
            "upholding kinship ties, kindness to neighbors, mercy to orphans, hospitality, gratitude, "
            "speech, and noble character in everyday social life."
        ),
    },
    14: {
        "name_ar": "سنن الدارمي",
        "name_en": "Sunan al-Darimi",
        "desc_en": (
            "Compiled by Imam Abdullah ibn Abd al-Rahman al-Darimi of Samarkand (181–255 AH), this "
            "revered collection (also called Musnad al-Darimi) opens with an extraordinary "
            "introductory chapter on the virtues of knowledge and adhering to the Sunnah, followed by "
            "jurisprudential chapters rich in high chains of narration. Classical scholars often "
            "ranked it among the finest works alongside the Six Books."
        ),
    },
    15: {
        "name_ar": "الأربعين القدسية",
        "name_en": "Forty Hadith Qudsi",
        "desc_en": (
            "A curated anthology of 40 sacred traditions (ahadith qudsiyah) in which the Prophet "
            "Muhammad ﷺ relays divine words from Allah Almighty directly. These deeply moving "
            "narrations illuminate divine mercy, repentance, sincere devotion, cosmic majesty, "
            "remembrance, and the intimate bond between the Creator and His servants."
        ),
    },
}

AR_DESC_FALLBACKS = {
    15: (
        "الأربعون القدسية مختارات موثّقة من أربعين حديثاً قدسياً يروي فيها النبي ﷺ معاني ربانية "
        "مباشرة عن الله تعالى بلفظه الشريف. تتناول هذه الأحاديث الجليلة سعة رحمة الله، والتوحيد، "
        "والإخلاص، والتوبة، وفضل الذكر، ومقام العبودية، وهي من أرقّ النصوص النبوية أثراً في القلوب "
        "مع إثبات التخريج المضمّن لأحاديثها."
    ),
}

# Accurate, distinct biographies for all 14 authors (Arabic & English).
# For Bukhari (1) and Nawawi (9) Arabic bios, the authentic Zirikli biographies
# already stored in intl_ar.arb are preserved automatically when present.
AUTHORS_SEED = [
    {
        "id": 1,
        "key": "bukhariName",
        "birth": 194,
        "death": 256,
        "name_ar": "الإمام محمد بن إسماعيل البخاري",
        "name_en": "Imam Muhammad ibn Ismail al-Bukhari",
        "bio_ar": "",  # Preserved from Zirikli in intl_ar.arb
        "bio_en": (
            "Abu Abdullah Muhammad ibn Ismail al-Bukhari (194–256 AH / 810–870 CE) was born in Bukhara "
            "and became the undisputed master of hadith criticism in Islamic history. At age sixteen he "
            "traveled for Hajj and spent sixteen years journeying through the Hijaz, Iraq, Egypt, and "
            "the Levant, studying under more than a thousand teachers. From 600,000 memorized reports "
            "he selected Sahih al-Bukhari, universally recognized as the most authentic book after the "
            "Quran. Among his other renowned works are Al-Adab al-Mufrad, Al-Tarikh al-Kabir, and "
            "Khalq Af'al al-'Ibad. He passed away in Khartank near Samarkand."
        ),
    },
    {
        "id": 2,
        "key": "muslimName",
        "birth": 204,
        "death": 261,
        "name_ar": "الإمام مسلم بن الحجاج القشيري النيسابوري",
        "name_en": "Imam Muslim ibn al-Hajjaj al-Naysaburi",
        "bio_ar": (
            "مسلم بن الحجاج (204 - 261 هـ = 819 - 875 م)\n\n"
            "أبو الحسين مسلم بن الحجاج بن مسلم القشيري النيسابوري، إمام حافظ وأحد أعلام علم الحديث "
            "في الإسلام. وُلد في نيسابور بخراسان ورحل في طلب الحديث إلى الحجاز والعراق ومصر والشام، "
            "وأخذ عن الإمام البخاري ويحيى بن معين وأحمد بن حنبل وإسحاق بن راهويه وغيرهم.\n\n"
            "يُعدّ كتابه «المسند الصحيح المختصر» (صحيح مسلم) أصحّ كتاب بعد القرآن وصحيح البخاري، "
            "ويمتاز ببديع الترتيب وجمع طرق الحديث الواحد في موضع واحد مع مقدمة علمية نفيسة في "
            "أصول رواية الحديث. ومن مؤلفاته: «التمييز»، و«الكنى والأسماء»، و«الطبقات»، و«المنفردات "
            "والوحدان». تُوفّي في نيسابور ودُفن فيها."
        ),
        "bio_en": (
            "Abu al-Husayn Muslim ibn al-Hajjaj al-Qushayri (204–261 AH / 819–875 CE) was born in "
            "Nishapur and became one of the foremost pillars of hadith scholarship. He traveled widely "
            "across the Hijaz, Iraq, Egypt, and Syria, studying under masters including Ahmad ibn "
            "Hanbal, Ishaq ibn Rahawayh, and Imam al-Bukhari—for whom he held deep reverence. His "
            "magnum opus, Sahih Muslim, is celebrated for its unmatched structural coherence, gathering "
            "parallel chains and subtle wording differences together in one place alongside a classic "
            "introduction on isnad criticism. His other works include Al-Tamyiz, Al-Kuna wal-Asma, and "
            "Al-Tabaqat. He died in Nishapur."
        ),
    },
    {
        "id": 3,
        "key": "abudawudName",
        "birth": 202,
        "death": 275,
        "name_ar": "الإمام سليمان بن الأشعث أبو داود السجستاني",
        "name_en": "Imam Abu Dawud Sulayman ibn al-Ash'ath al-Sijistani",
        "bio_ar": (
            "أبو داود السجستاني (202 - 275 هـ = 817 - 889 م)\n\n"
            "سليمان بن الأشعث بن إسحاق الأزدي السجستاني، شيخ أهل الحديث في عصره وصاحب كتاب «السنن» "
            "أحد الكتب الستة المعتمدة. رحل إلى بغداد والبصرة والكوفة ومكة والمدينة ودمشق ومصر، وتلمذ "
            "على الإمام أحمد بن حنبل ولازمه مدة طويلة وتأثر بمنهجه الفقهي والحديثي.\n\n"
            "انتقى كتابه «سنن أبي داود» من خمس مئة ألف حديث، فجمع فيه نحو 5,276 حديثاً مركّزاً على "
            "أحاديث الأحكام الفقهية، حتى قال العلماء إنه يكفي المجتهد في بابه. من تصانيفه الأخرى: "
            "«المراسيل»، و«الناسخ والمنسوخ»، و«مسائل الإمام أحمد». نزل البصرة بطلب من واليها الموفق "
            "بغية إحياء علوم الحديث فيها وتوفي بها."
        ),
        "bio_en": (
            "Abu Dawud Sulayman ibn al-Ash'ath al-Sijistani (202–275 AH / 817–889 CE) was a towering "
            "jurist-traditionist who journeyed across Iraq, the Hijaz, Egypt, Syria, and Khorasan. He "
            "was among the closest disciples of Imam Ahmad ibn Hanbal, absorbing his deep concern for "
            "juristic application of the Sunnah. Selected from 500,000 narrations, his Sunan Abi Dawud "
            "focuses directly on legal rulings (ahkam) and is praised by classical jurists as one of "
            "the most indispensable books for derived law. Among his other writings are Al-Marasil and "
            "Masa'il al-Imam Ahmad. He spent his final years teaching in Basra, where he died."
        ),
    },
    {
        "id": 4,
        "key": "tirmidhiName",
        "birth": 209,
        "death": 279,
        "name_ar": "الإمام أبو عيسى محمد بن عيسى الترمذي",
        "name_en": "Imam Abu Isa Muhammad ibn Isa at-Tirmidhi",
        "bio_ar": (
            "الترمذي (209 - 279 هـ = 824 - 892 م)\n\n"
            "أبو عيسى محمد بن عيسى بن سَورة الترمذي السلمي، حافظ نقّاد وفقيه جليل. وُلد بترمذ "
            "ورحل إلى خراسان والعراق والحجاز، وتتلمذ على الإمام البخاري ولازمه حتى شهد له البخاري "
            "قائلاً: «ما انتفعتُ بك أكثر مما انتفعتَ بي». كما روى عن الإمام مسلم وأبي داود.\n\n"
            "أشهر مؤلفاته «الجامع الكبير» المعروف بـ «جامع الترمذي» أو «سنن الترمذي» أحد الكتب "
            "الستة المعتمدة، وتميّز ببيان درجة الحديث، وذكر مذاهب الفقهاء (كأبي حنيفة ومالك والشافعي "
            "وأحمد)، والإشارة إلى ما في الباب من شواهد. ومن بدائع تصانيفه «الشمائل المحمدية» في "
            "أوصاف النبي ﷺ وآدابه، و«العلل الكبير». أُصيب بالعمى في أواخر عمره وتوفي بترمذ."
        ),
        "bio_en": (
            "Abu Isa Muhammad ibn Isa at-Tirmidhi (209–279 AH / 824–892 CE) was born in Termez (in "
            "modern-day Uzbekistan) and rose to fame as a brilliant critic and jurist. He was the "
            "closest student of Imam al-Bukhari, who remarked to him, 'I have benefited from you more "
            "than you have benefited from me.' His foremost masterpiece is Al-Jami' al-Kabir (Jami' "
            "at-Tirmidhi), one of the canonical Six Books, pioneering systematic grading after each "
            "hadith and comparative discussion of the legal schools. His beloved Shama'il Muhammadiyyah "
            "is the premier classic on the Prophet's ﷺ character and appearance. He died in Termez."
        ),
    },
    {
        "id": 5,
        "key": "nasaiName",
        "birth": 215,
        "death": 303,
        "name_ar": "الإمام أبو عبد الرحمن أحمد بن شعيب النسائي",
        "name_en": "Imam Abu Abd al-Rahman Ahmad ibn Shu'ayb an-Nasa'i",
        "bio_ar": (
            "النسائي (215 - 303 هـ = 830 - 915 م)\n\n"
            "أبو عبد الرحمن أحمد بن شعيب بن علي الخراساني النسائي، إمام الحفاظ في عصره وأشدّ أصحاب "
            "السنن شرطاً في نقد الرجال. وُلد بنسا في خراسان، وارتحل إلى الحجاز والعراق والشام "
            "والجزيرة ومصر، واستقر بمصر زماناً طويلاً يُدرّس ويفيد.\n\n"
            "صنّف «السنن الكبرى»، ثم انتقى منها أصحّها وألطفها في «السنن الصغرى» المعروفة بـ "
            "«المجتبى» أو «سنن النسائي»، وهي أحد الكتب الستة المعتمدة وتضم نحو 5,768 حديثاً، وقد "
            "تميّزت بدقة التبويب واستنباط العلل الخفية. ومن مؤلفاته: «الخصائص»، و«عمل اليوم والليلة»، "
            "و«الضعفاء والمتروكين». تُوفّي بالرملة في فلسطين (وقيل بمكة ودُفن بين الصفا والمروة)."
        ),
        "bio_en": (
            "Abu Abd al-Rahman Ahmad ibn Shu'ayb an-Nasa'i (215–303 AH / 830–915 CE) was born in Nasa "
            "(modern-day Turkmenistan) and settled for decades in Egypt after wide travels across "
            "Khorasan, Iraq, the Hijaz, and Syria. Recognized as the leading hadith critic of his "
            "generation, he applied the most exacting standards for narrator reliability among the "
            "Four Sunan. After compiling Al-Sunan al-Kubra, he distilled its finest authenticated "
            "narrations into Al-Mujtaba (Sunan an-Nasa'i). His other works include Amal al-Yawm "
            "wal-Laylah and Al-Du'afa wal-Matrukin. He passed away in Ramla, Palestine."
        ),
    },
    {
        "id": 6,
        "key": "ibnmajahName",
        "birth": 209,
        "death": 273,
        "name_ar": "الإمام محمد بن يزيد بن ماجه القزويني",
        "name_en": "Imam Muhammad ibn Yazid Ibn Majah al-Qazwini",
        "bio_ar": (
            "ابن ماجه (209 - 273 هـ = 824 - 887 م)\n\n"
            "أبو عبد الله محمد بن يزيد بن ماجه الربعي بالولاء القزويني، حافظ مفسّر ومؤرّخ. وُلد "
            "بقزوين وارتحل في طلب الحديث إلى الري وبغداد والبصرة والكوفة ومصر والشام والحجاز، وسمع "
            "من كبار مشايخ عصره كأبي بكر بن أبي شيبة ومحمد بن عبد الله بن نمير.\n\n"
            "أشهر آثاره كتاب «السنن» المعروف بـ «سنن ابن ماجه» سادس الكتب الستة المعتمدة، ويضم نحو "
            "4,345 حديثاً مرتبة على أبواب الفقه بعد مقدمة جليلة في اتباع السنة والعمل بها، وتفرّد "
            "بزوائد نفيسة لا توجد في الكتب الخمسة الأخرى. ومن تصانيفه المفقودة: «التفسير»، و«تاريخ "
            "قزوين». تُوفّي في قزوين."
        ),
        "bio_en": (
            "Abu Abdullah Muhammad ibn Yazid Ibn Majah al-Qazwini (209–273 AH / 824–887 CE) was a "
            "prominent hadith master, Quran exegete, and historian born in Qazvin. He traveled to "
            "Baghdad, Basra, Kufa, Damascus, Egypt, and the Hijaz, narrating from celebrated masters "
            "such as Abu Bakr ibn Abi Shaybah. His Sunan Ibn Majah completes the canonical Six Books, "
            "opening with a notable introductory section on following the Sunnah and preserving over "
            "4,300 reports including unique narrations absent from the other five. He also authored a "
            "tafsir and a history of Qazvin, where he died."
        ),
    },
    {
        "id": 7,
        "key": "malikName",
        "birth": 93,
        "death": 179,
        "name_ar": "الإمام مالك بن أنس",
        "name_en": "Imam Malik ibn Anas",
        "bio_ar": (
            "الإمام مالك (93 - 179 هـ = 712 - 795 م)\n\n"
            "أبو عبد الله مالك بن أنس الأصبحي الحميري، إمام دار الهجرة وأحد الأئمة الأربعة المتبوعين "
            "عند أهل السنة والجماعة. وُلد ونشأ وتوفي بالمدينة المنورة ولم يغادرها إلا إلى مكة للحج، "
            "فتلقّى العلم مباشرة من كبار التابعين كنافع مولى ابن عمر، والزهري، وجعفر الصادق، وربيعة "
            "الرأي.\n\n"
            "كتابه الخالد «الموطأ» من أقدم دواوين الحديث والفقه المدوّنة التي وصلت إلينا، أمضى في "
            "تحريره وتنقيحه نحو أربعين سنة، فجمع فيه الأحاديث المسندة وآثار الصحابة وفتاوى التابعين "
            "وما عليه عمل أهل المدينة. قال فيه الإمام الشافعي: «ما على ظهر الأرض كتاب بعد كتاب الله "
            "أصحّ من كتاب مالك». دُفن بالبقيع في المدينة المنورة."
        ),
        "bio_en": (
            "Abu Abdullah Malik ibn Anas al-Asbahi (93–179 AH / 712–795 CE), revered as the Imam of "
            "Dar al-Hijrah and founder of the Maliki school of jurisprudence, lived his entire life in "
            "Medina, leaving only for pilgrimage to Mecca. He studied directly under senior Successors "
            "including Nafi' (freedman of Ibn Umar), Ibn Shihab al-Zuhri, and Rabi'at al-Ra'y. He "
            "refined his monumental Al-Muwatta over forty years, weaving Prophetic traditions with "
            "Companions' verdicts and Medinan practice. Imam al-Shafi'i famously regarded it as the "
            "soundest book on earth after the Quran before the emergence of Sahih al-Bukhari. He is "
            "buried in Jannat al-Baqi."
        ),
    },
    {
        "id": 8,
        "key": "ahmedName",
        "birth": 164,
        "death": 241,
        "name_ar": "الإمام أحمد بن حنبل",
        "name_en": "Imam Ahmad ibn Hanbal",
        "bio_ar": (
            "الإمام أحمد بن حنبل (164 - 241 هـ = 780 - 855 م)\n\n"
            "أبو عبد الله أحمد بن محمد بن حنبل الشيباني الذهلي، إمام أهل السنة والجماعة وأحد الأئمة "
            "الأربعة. وُلد ببغداد ونشأ يتيماً في رعاية أمه الصالحة، وطلب العلم في بغداد ثم رحل إلى "
            "الكوفة والبصرة والحجاز واليمن والشام، وأخذ الفقه عن الإمام الشافعي والحديث عن سفيان بن "
            "عيينة وهشيم ويحيى بن سعيد القطان وعبد الرزاق الصنعاني.\n\n"
            "صنّف ديوانه العظيم «المسند» فرتّبه على أسماء الصحابة، مبتدئاً بالعشرة المبشرين بالجنة، "
            "وأودع فيه قرابة سبعة وعشرين ألف حديث بالمكرر. ومن كتبه: «الزهد»، و«العلل ومعرفة "
            "الرجال»، و«الأشربة»، و«الورع». اشتهر بثباته العظيم في المحنة، وتوفي ببغداد في جنازة "
            "مشهودة."
        ),
        "bio_en": (
            "Abu Abdullah Ahmad ibn Muhammad ibn Hanbal al-Shaybani (164–241 AH / 780–855 CE), eponym "
            "of the Hanbali school and steadfast champion of Sunni orthodoxy, was born in Baghdad and "
            "raised in modest piety by his devoted mother. He studied jurisprudence under Imam "
            "al-Shafi'i and traveled to Kufa, Basra, Mecca, Medina, Yemen, and Syria to collect "
            "traditions. His monumental Musnad, arranged by Companion narrator rather than topic, is "
            "one of the largest classical hadith encyclopedias. He also authored Al-Zuhd, Al-Wara', "
            "and Al-'Ilal wa Ma'rifat al-Rijal. Remembered for extraordinary courage during the "
            "Mihnah trial, he died in Baghdad."
        ),
    },
    {
        "id": 9,
        "key": "alnawawiName",
        "birth": 631,
        "death": 676,
        "name_ar": "الإمام يحيى بن شرف النووي",
        "name_en": "Imam Yahya ibn Sharaf al-Nawawi",
        "bio_ar": "",  # Preserved from Zirikli in intl_ar.arb
        "bio_en": (
            "Abu Zakariya Yahya ibn Sharaf al-Nawawi (631–676 AH / 1233–1277 CE) was born in Nawa in "
            "southern Syria and spent his scholarly life in Damascus. Renowned for ascetic devotion, "
            "deep humility, and phenomenal productivity despite dying at just forty-five, he became "
            "a pillar of both Shafi'i jurisprudence and hadith science. His timeless works include "
            "Riyad as-Salihin, Al-Arba'in al-Nawawiyah, Al-Adhkar, Al-Minhaj fi Sharh Sahih Muslim, "
            "Minhaj al-Talibin, and Al-Majmu'. He returned to Nawa shortly before his passing and is "
            "buried there."
        ),
    },
    {
        "id": 10,
        "key": "darimiName",
        "birth": 181,
        "death": 255,
        "name_ar": "الإمام أبو محمد عبد الله بن عبد الرحمن الدارمي",
        "name_en": "Imam Abdullah ibn Abd al-Rahman al-Darimi",
        "bio_ar": (
            "الدارمي (181 - 255 هـ = 797 - 869 م)\n\n"
            "أبو محمد عبد الله بن عبد الرحمن بن الفضل الدارمي التميمي السمرقندي، حافظ إمام ومفسّر "
            "وفقيه من كبار شيوخ أصحاب الصحيح والسنن؛ فقد روى عنه الإمام مسلم، وأبو داود، والترمذي، "
            "وانتفعوا بعلمه وورعه. رحل إلى الحرمين والعراق ومصر والشام ثم ولي القضاء بسمرقند لفترة "
            "وجيزة.\n\n"
            "أشهر مؤلفاته «السنن» المعروف بـ «مسند الدارمي» أو «سنن الدارمي»، وهو من أجلّ دواوين "
            "السنة (وإن لم يكن من الكتب الستة المشهورة، إذ عدّه جمع من الحفاظ كابن الصلاح وابن حجر "
            "يلي الستة أو يحلّ محل السادس في علو إسناده). ويتميّز بمقدمة حافلة في العلم وآدابه "
            "واتباع السنة. تُوفّي بسمرقند."
        ),
        "bio_en": (
            "Abu Muhammad Abdullah ibn Abd al-Rahman al-Darimi (181–255 AH / 797–869 CE) was a revered "
            "hadith master, jurist, and exegete from Samarkand whose students included Imam Muslim, "
            "Abu Dawud, and at-Tirmidhi. He journeyed through the Hijaz, Iraq, Egypt, and Syria before "
            "briefly serving as judge of Samarkand. His celebrated Sunan (also called Musnad al-Darimi) "
            "is NOT one of the canonical Six Books, though classical masters such as Ibn al-Salah and "
            "Ibn Hajar praised it right alongside them for its elevated chains and remarkable "
            "introductory chapter on seeking knowledge and honoring the Sunnah. He died in Samarkand."
        ),
    },
    {
        "id": 11,
        "key": "shahwaliullah40Name",
        "birth": 1114,
        "death": 1176,
        "name_ar": "الإمام شاه ولي الله الدهلوي",
        "name_en": "Imam Shah Waliullah al-Dihlawi",
        "bio_ar": (
            "الشاه ولي الله الدهلوي (1114 - 1176 هـ = 1703 - 1762 م)\n\n"
            "أحمد بن عبد الرحيم الفاروقي الدهلوي، محدّث مجدّد وفقيه ومفكر إسلامي كبير من أعلام "
            "الهند في القرن الثاني عشر الهجري. نشأ في بيت علم وتصوّف سني، ورحل إلى الحجاز فأخذ "
            "علوم الحديث عن كبار مشايخ الحرمين مثل أبي طاهر الكوراني.\n\n"
            "أسهم في إحياء دراسة الموطأ وصحيح البخاري في شبه القارة الهندية، وأشهر مصنفاته: "
            "«حجة الله البالغة» في أسرار الشريعة ومقاصدها، و«الفوز الكبير في أصول التفسير»، "
            "و«المسوّى» شرح الموطأ، و«الإنصاف في بيان أسباب الاختلاف». تُوفّي في دلهي."
        ),
        "bio_en": (
            "Ahmad ibn Abd al-Rahim, famously known as Shah Waliullah al-Dihlawi (1114–1176 AH / "
            "1703–1762 CE), was an influential Indian hadith scholar, jurist, and reformer. After "
            "studying in Delhi he traveled to Mecca and Medina to master hadith under leading Hijazi "
            "scholars such as Abu Tahir al-Kurani, catalyzing a renaissance of hadith scholarship "
            "across South Asia. His masterworks include Hujjat Allah al-Balighah on the wisdom of "
            "Islamic law, Al-Fawz al-Kabir on Quranic exegesis, and Al-Musawwa on Muwatta Malik."
        ),
    },
    {
        "id": 12,
        "key": "tabriziName",
        "birth": 660,
        "death": 741,
        "name_ar": "الإمام ولي الدين الخطيب التبريزي",
        "name_en": "Imam Wali al-Din al-Khatib at-Tabrizi",
        "bio_ar": (
            "الخطيب التبريزي (ت 741 هـ = 1340 م)\n\n"
            "ولي الدين أبو عبد الله محمد بن عبد الله الخطيب التبريزي، محدّث فاضل ومؤلّف «مشكاة "
            "المصابيح» أحد أشهر الكتب الجامعة للأحاديث المختارة في العبادات والآداب والرقائق. "
            "بنى كتابه سنة 737 هـ على أصل «مصابيح السنة» للإمام البغوي، فرتّبه وهذّبه وخرّج "
            "أحاديثه من الصحيحين والسنن والمسند، وأضاف إليه فصولاً ثالثة نافعة بمتابعة شيخه "
            "الإمام الطيبي. توفي نحو سنة 741 هـ."
        ),
        "bio_en": (
            "Wali al-Din Muhammad ibn Abdullah al-Khatib at-Tabrizi (d. 741 AH / 1340 CE) was the "
            "noted compiler of Mishkat al-Masabih, one of the most widely taught anthologies of "
            "selected hadiths on creed, worship, ethics, and spirituality. Completed in 737 AH at the "
            "encouragement of his teacher Imam al-Tibi, it expanded Imam al-Baghawi's Masabih "
            "al-Sunnah by verifying sources from the Six Books and Musnad Ahmad."
        ),
    },
    {
        "id": 13,
        "key": "ibnhijrName",
        "birth": 773,
        "death": 852,
        "name_ar": "الحافظ ابن حجر العسقلاني",
        "name_en": "Al-Hafiz Ibn Hajar al-Asqalani",
        "bio_ar": (
            "ابن حجر العسقلاني (773 - 852 هـ = 1372 - 1449 م)\n\n"
            "أبو الفضل شهاب الدين أحمد بن علي بن حجر الكناني العسقلاني، شيخ الإسلام وأمير المؤمنين "
            "في الحديث. وُلد ونشأ بالقاهرة وتلقّى علوم الحديث عن الحافظ العراقي وغيره، ورحل إلى "
            "الشام واليمن والحجاز، وتولّى قضاء القضاة بمصر مرات عدة.\n\n"
            "صنّف أعظم شروح السنة: «فتح الباري بشرح صحيح البخاري» الذي استغرق في تأليفه نحو خمس "
            "وعشرين سنة، كما صنّف «بلوغ المرام من أدلة الأحكام»، و«نخبة الفكر» في مصطلح الحديث، "
            "و«الإصابة في تمييز الصحابة»، و«تهذيب التهذيب». تُوفّي بالقاهرة ودُفن بالقرافة."
        ),
        "bio_en": (
            "Shihab al-Din Ahmad ibn Ali Ibn Hajar al-Asqalani (773–852 AH / 1372–1449 CE), revered "
            "as Shaykh al-Islam and Commander of the Faithful in Hadith, was born and flourished in "
            "Cairo, studying closely under Al-Hafiz al-'Iraqi and traveling across Syria, Yemen, and "
            "the Hijaz. He served repeatedly as Chief Judge of Egypt. His crowning achievement is Fath "
            "al-Bari—the most celebrated commentary on Sahih al-Bukhari—alongside Bulugh al-Maram, "
            "Nukhbat al-Fikar, Al-Isabah, and Tahdhib al-Tahdhib. He passed away in Cairo."
        ),
    },
    {
        "id": 14,
        "key": "aliBinNayifName",
        "birth": 0,
        "death": 0,
        "name_ar": "مختارات الأحاديث القدسية (أربعون حديثاً قدسياً)",
        "name_en": "Classical Forty Hadith Qudsi Anthology",
        "bio_ar": (
            "الأحاديث القدسية هي ما يرويه النبي ﷺ عن ربّه تبارك وتعالى، فتُجمع في كتب مستقلة "
            "لإبراز معاني الجلال والرحمة والتقرب إلى الله تعالى. وقد اعتنى العلماء عبر العصور "
            "بتجريد أربعين حديثاً قدسياً متداولة لتيسير حفظها وتدبّرها، مع بيان تخريج كل حديث "
            "من دواوين السنة المعتمدة."
        ),
        "bio_en": (
            "Ahadith Qudsi (sacred traditions) are narrations in which the Prophet Muhammad ﷺ conveys "
            "divine meanings directly from Allah Almighty. Across the centuries, scholars compiled "
            "concise forty-hadith collections of these sacred texts to facilitate memorization and "
            "contemplation alongside documented references from the canonical collections."
        ),
    },
]

# 12 curated thematic topics populated exclusively from verified Sahih/Hasan hadiths
TOPICS_SEED = [
    {
        "id": 1,
        "slug": "faith_tawheed",
        "icon": "sparkles",
        "title_ar": "الإيمان والتوحيد",
        "title_en": "Faith & Tawheed",
        "subtitle_ar": "أركان الإيمان والإخلاص وتوحيد الله",
        "subtitle_en": "Pillars of faith, sincerity, and monotheism",
        "keywords": ["الايمان", "لا اله الا الله", "توحيد", "النية", "النيات", "اركان الاسلام", "جبريل", "القدر", "الاحسان", "الاخلاص"],
    },
    {
        "id": 2,
        "slug": "prayer_purification",
        "icon": "mosque",
        "title_ar": "الصلاة والطهارة",
        "title_en": "Prayer & Purification",
        "subtitle_ar": "الوضوء والخشوع وفضائل الصلوات الخمس",
        "subtitle_en": "Ablution, humility, and the five daily prayers",
        "keywords": ["الصلاه", "الصلوات", "الوضوء", "الطهاره", "الركوع", "السجود", "صلاه الجماعه", "صلاه الفجر", "صلاه الليل", "الاذان"],
    },
    {
        "id": 3,
        "slug": "dhikr_dua",
        "icon": "favorite",
        "title_ar": "الذكر والدعاء",
        "title_en": "Dhikr & Supplication",
        "subtitle_ar": "أذكار القلوب وفضل الدعاء والاستغفار",
        "subtitle_en": "Remembrance, invocations, and seeking forgiveness",
        "keywords": ["الذكر", "يذكر الله", "الدعاء", "يدعو", "استغفر", "سبحان الله", "الحمد لله", "الله اكبر", "لا حول ولا قوه", "الصلاه علي النبي"],
    },
    {
        "id": 4,
        "slug": "quran_virtues",
        "icon": "menu_book",
        "title_ar": "القرآن وفضائله",
        "title_en": "The Noble Quran",
        "subtitle_ar": "فضل تلاوة القرآن وحفظه والعمل به",
        "subtitle_en": "Virtues of reciting, learning, and living the Quran",
        "keywords": ["القران", "تلاوه", "سوره الفاتحه", "ايه الكرسي", "اهل القران", "تعلم القران", "حفظ القران", "المصحف", "قراءه القران"],
    },
    {
        "id": 5,
        "slug": "parents_kinship",
        "icon": "family_restroom",
        "title_ar": "بر الوالدين وصلة الرحم",
        "title_en": "Parents & Family Ties",
        "subtitle_ar": "الإحسان إلى الوالدين والأقارب والجيران",
        "subtitle_en": "Honoring parents, relatives, and neighbors",
        "keywords": ["الوالدين", "بر الوالدين", "امه", "ابيه", "صله الرحم", "الرحم", "عقوق", "بالوالدين", "الجار", "اكرام الضيف"],
    },
    {
        "id": 6,
        "slug": "character_manners",
        "icon": "volunteer_activism",
        "title_ar": "الأخلاق والآداب",
        "title_en": "Character & Manners",
        "subtitle_ar": "حسن الخلق والصدق والحياء والرفق والرحمة",
        "subtitle_en": "Good character, honesty, modesty, and mercy",
        "keywords": ["حسن الخلق", "الاخلاق", "الصدق", "الحياء", "الرفق", "الرحمه", "اللسان", "الغيبه", "الغضب", "التبسم", "التواضع"],
    },
    {
        "id": 7,
        "slug": "repentance_patience",
        "icon": "self_improvement",
        "title_ar": "التوبة والصبر والابتلاء",
        "title_en": "Repentance & Patience",
        "subtitle_ar": "سعة رحمة الله والرضا عند الشدائد",
        "subtitle_en": "Allah's mercy, turning back, and perseverance",
        "keywords": ["التوبه", "يتوب", "الصبر", "صبرا", "الابتلاء", "المصيبه", "المغفره", "غفر له", "الرضا", "الفرج", "الكرب"],
    },
    {
        "id": 8,
        "slug": "charity_zakat",
        "icon": "card_giftcard",
        "title_ar": "الصدقة والزكاة والإنفاق",
        "title_en": "Charity & Zakat",
        "subtitle_ar": "فضل الإنفاق وكفالة اليتيم وتفريج الكربات",
        "subtitle_en": "Giving, caring for orphans, and relieving hardship",
        "keywords": ["الصدقه", "يتصدق", "تصدق", "الزكاه", "الانفاق", "اليتيم", "كافل اليتيم", "المسكين", "الفقير", "السخي", "معروف"],
    },
    {
        "id": 9,
        "slug": "fasting_ramadan",
        "icon": "nights_stay",
        "title_ar": "الصيام ورمضان",
        "title_en": "Fasting & Ramadan",
        "subtitle_ar": "أحكام الصوم وقيام رمضان وليلة القدر",
        "subtitle_en": "Fasting rulings, Taraweeh, and Laylat al-Qadr",
        "keywords": ["رمضان", "الصيام", "الصوم", "صائم", "ليله القدر", "السحور", "الفطر", "الافطار", "الريان", "شوال", "عرفه", "عاشوراء"],
    },
    {
        "id": 10,
        "slug": "marriage_family",
        "icon": "home",
        "title_ar": "الأسرة والزواج والتربية",
        "title_en": "Family & Marriage",
        "subtitle_ar": "حقوق الزوجين وتربية الأبناء والمودة",
        "subtitle_en": "Spousal rights, mercy at home, and raising children",
        "keywords": ["النكاح", "الزواج", "الزوجه", "الزوج", "المراه", "النساء", "الاولاد", "البنات", "استوصوا بالنساء", "خيركم لاهله", "العقيقه"],
    },
    {
        "id": 11,
        "slug": "transactions_justice",
        "icon": "balance",
        "title_ar": "المعاملات والعدل والأمانة",
        "title_en": "Justice & Honesty",
        "subtitle_ar": "آداب البيع وأداء الأمانة وتحريم الظلم والغش",
        "subtitle_en": "Fair trade, trusts, and forbidding oppression",
        "keywords": ["العدل", "الظلم", "الامانه", "البيع", "الشراء", "التاجر", "الغش", "الربا", "الدين", "القرض", "القضاء", "الشهاده", "الرشوه"],
    },
    {
        "id": 12,
        "slug": "hereafter_paradise",
        "icon": "wb_sunny",
        "title_ar": "الرقائق والجنة والنار",
        "title_en": "Heart Softeners & Hereafter",
        "subtitle_ar": "الزهد وذكر الموت والترغيب في الجنة",
        "subtitle_en": "Remembrance of death, Paradise, and spiritual awakening",
        "keywords": ["الجنه", "الفردوس", "النار", "جهنم", "الموت", "القبر", "يوم القيامه", "الحساب", "الميزان", "الشفاعه", "الزهد", "الدنيا"],
    },
]

# Verified classical Gharib al-Hadith lexicon entries (drawn from Ibn al-Athir's
# Al-Nihayah fi Gharib al-Hadith wal-Athar and classic Arabic commentaries).
# Keys will be normalized using normalize_arabic() during DB build.
GHARIB_WORDS_SEED = [
    ("مَآثِم", "المآثم جمع مأثم: الذنب والإثم وكل ما يُعاقَب عليه.", "Sins and misdeeds."),
    ("مَرَّة", "المِرَّة: القوة وشدة البدن والعقل.", "Strength and soundness of body or mind."),
    ("أَضْغَاث", "أضغاث أحلام: الرؤى المختلطة المضطربة التي لا تأويل لها.", "Confused, meaningless dreams."),
    ("حَزْن", "الحَزْن: الأرض الغليظة الوعرة (ويُروى خَضْم).", "Rough, hard ground."),
    ("كَثِيب", "الكَثِيب: التلّ المجتمع من الرمل.", "A mound or dune of sand."),
    ("غَدِير", "الغَدِير: مستنقع ماء المطر في الأرض.", "A pool or pond of rainwater."),
    ("صَعِيد", "الصَّعِيد: وجه الأرض وترابها الطاهر.", "Clean earth or surface ground used for tayammum."),
    ("نَقِير", "النَّقِير: النقرة الصغيرة في ظهر نواة التمرة، يُضرب به المثل في الشيء القليل.", "The tiny groove on a date-pit (a metaphor for something minuscule)."),
    ("قِطْمِير", "القِطْمِير: القشرة الرقيقة التي فوق نواة التمرة.", "The thin membrane around a date-pit."),
    ("فَتِيل", "الفَتِيل: الخيط الدقيق في شقّ نواة التمرة.", "The fine thread inside the cleft of a date-pit."),
    ("خَصَاصَة", "الخَصَاصَة: الفقر الشديد والحاجة الماسّة.", "Severe poverty and pressing need."),
    ("قَتُور", "القَتُور: الشحيح المُضيِّق في النفقة.", "Stingy, overly sparing in spending."),
    ("مُتَرِّب", "مَتْرَبَة: الفقر الشديد حتى كأن صاحبه لَصِقَ بالتراب.", "Extreme poverty and destitution."),
    ("تَرِبَتْ", "تَرِبَتْ يداك: كلمة عربية جرت على الألسنة بمعنى الحثّ والتنبيه لا الدعاء حقيقةً.", "Literally 'may your hands be dusty'—an Arabic idiom expressing urging or mild surprise, not a curse."),
    ("وَيْح", "وَيْح: كلمة رحمة وتوجّع لمن وقع في هلكة أو مشقة.", "An expression of pity and compassion."),
    ("ثَكِلَتْكَ", "ثَكِلَتْكَ أمك: عبارة عربية تُقال للتعجب والتنبيه والحث لا لقصد الدعاء.", "An Arabic idiom used to emphasize or alert, not meant literally."),
    ("حَطَام", "حُطَام الدنيا: ما يتفتت ويفنى من متاعها وزينتها.", "The fleeting, perishable possessions of this world."),
    ("زَهْرَة", "زهرة الدنيا: نضارتها وزينتها الفانية.", "The blooming, temporary splendor of worldly life."),
    ("لَغْو", "اللَّغْو: الكلام الباطل أو غير النافع الذي لا خير فيه.", "Idle, vain, or useless speech."),
    ("رَفَث", "الرَّفَث: الفحش من القول أو ما يتصل بالجماع في الإحرام والصيام.", "Obscene speech or marital intimacy during ihram/fasting."),
    ("فُسُوق", "الفُسُوق: الخروج عن طاعة الله وارتكاب المعاصي.", "Defiance, sinfulness, and crossing Allah's limits."),
    ("جِدَال", "الجِدَال: الخصومة والمماراة بالباطل.", "Quarrelsome, fruitless argumentation."),
    ("بُهْتَان", "البُهْتَان: أن تذكر أخاك بما ليس فيه من الكذب والافتراء.", "Slander; falsely accusing someone of what they did not do."),
    ("نَمِيمَة", "النَّمِيمَة: نقل الكلام بين الناس على جهة الإفساد وإيقاع العداوة.", "Tale-bearing intended to sow discord between people."),
    ("غِيبَة", "الغِيبَة: ذكرك أخاك الغائب بما يكره وإن كان فيه.", "Backbiting; mentioning someone in their absence in a way they dislike."),
    ("هُزُو", "الهُزُو: السخرية والاستهزاء والانتقاص.", "Mockery and ridicule."),
    ("عَبَث", "العَبَث: اللعب والفعل الذي لا فائدة ولا حكمة فيه.", "Frivolous, purposeless action."),
    ("وَرَع", "الوَرَع: الكفّ عن الشبهات والمحارم خشية الوقوع في الحرام.", "Scrupulous piety; avoiding doubtful matters out of caution."),
    ("زُهْد", "الزُّهْد: ترك ما لا ينفع في الآخرة وإعراض القلب عن التعلّق بالدنيا.", "Detachment of the heart from worldly excess."),
    ("قَنَاعَة", "القَنَاعَة: الرضا بما قسم الله تعالى وعدم التطلّع إلى ما في أيدي الناس.", "Contentment with Allah's decree and provision."),
    ("حَيَاء", "الحَيَاء: خُلق يبعث على ترك القبيح ويمنع من التقصير في حق ذي الحق.", "Modesty and moral dignity that restrains from wrongdoing."),
    ("رِفْق", "الرِّفْق: اللين واللطف وحسن المعاملة والأخذ بالأيسر.", "Gentleness, kindness, and leniency."),
    ("حِلْم", "الحِلْم: ضبط النفس وكظم الغيظ عند الغضب مع القدرة.", "Forbearance and self-restraint while provoked."),
    ("طُمَأْنِينَة", "الطُّمَأْنِينَة: سكون القلب والبدن واستقرار الأعضاء في أركان الصلاة.", "Tranquility of heart and stillness in prayer postures."),
    ("خُشُوع", "الخُشُوع: حضور القلب وسكون الجوارح ذلاً وخضوعاً لله تعالى.", "Humility, presence of heart, and reverence before Allah."),
    ("قُنُوت", "القُنُوت: طول القيام في الصلاة والدعاء والدوام على الطاعة.", "Devoted standing, supplication, and obedience in prayer."),
    ("غُرَّة", "الغُرَّة: البياض في جبهة الفرس؛ وفي الحديث نور وجوه المتوضئين يوم القيامة.", "Blaze of light shining on the faces of believers from wudu."),
    ("تَحْجِيل", "التَّحْجِيل: البياض في قوائم الفرس؛ والمراد نور أيدي المتوضئين وأرجلهم يوم القيامة.", "Light radiating from the hands and feet due to ablution."),
    ("إِسْبَاغ", "إِسْبَاغ الوضوء: إتمامه وإبلاغ الماء إلى جميع المواضع الشرعية على الوجه الأكمل.", "Perfecting and thoroughly completing ablution."),
    ("مَضْمَضَة", "المَضْمَضَة: إدارة الماء في الفم وتحريكه ثم إخراجه.", "Rinsing the mouth with water."),
    ("اسْتِنْشَاق", "الاسْتِنْشَاق: جذب الماء بالنفس إلى داخل الأنف للتطهير.", "Drawing water into the nostrils to cleanse them."),
    ("اسْتِنْثَار", "الاسْتِنْثَار: إخراج الماء من الأنف بدفعه بالنفس.", "Expelling the rinsed water from the nostrils."),
    ("تَيَمُّم", "التَّيَمُّم: مسح الوجه واليدين بالتراب الطاهر بديلاً عن الماء عند فقده أو العجز عنه.", "Dry ablution with pure earth when water is unavailable or harmful."),
    ("جَنَابَة", "الجَنَابَة: حالة حدث أكبر توجب الغسل.", "State of major ritual impurity requiring ghusl."),
    ("صَبْوَة", "الصَّبْوَة: الميل إلى الهوى وجهالة الشباب.", "Youthful inclination toward folly or desire."),
    ("مَغْمَز", "المَغْمَز: العيب والموضع الذي يُطعَن به في الإنسان.", "A flaw or point of criticism."),
    ("سُبَات", "السُّبَات: النوم والراحة والانقطاع عن الحركة.", "Deep restful sleep and stillness."),
    ("هَجْعَة", "الهَجْعَة: نومة خفيفة من أول الليل أو بعضه.", "A light sleep during part of the night."),
    ("وِتْر", "الوِتْر: الفرد؛ وصلاة الوتر ركعة أو عدد فردي يُختَم به قيام الليل.", "Odd-numbered prayer concluding the night devotions."),
    ("تَهَجُّد", "التَّهَجُّد: قيام الليل للصلاة بعد النوم.", "Voluntary night prayer performed after sleeping."),
    ("تَثَاؤُب", "التَّثَاؤُب: فتح الفم لا إرادياً عند النعاس أو الكسل.", "Yawning from drowsiness or fatigue."),
    ("اسْتِهْلال", "الاسْتِهْلال: رفع الصوت بالبكاء عند الولادة أو التلبية في الحج.", "First cry of a newborn, or raising the voice with talbiyah."),
    ("تَلْبِيَة", "التَّلْبِيَة: قول المحرم «لبيك اللهم لبيك...» إجابةً لنداء الله.", "The pilgrim's chant: 'Here I am, O Allah, here I am.'"),
    ("رَمَل", "الرَّمَل: الإسراع في المشي مع تقارب الخطى في الأشواط الثلاثة الأولى من الطواف.", "Brisk walking with short steps during the first three circuits of tawaf."),
    ("اضْطِبَاع", "الاضْطِبَاع: جعل وسط الرداء تحت الإبط الأيمن وطرفيه على الكتف الأيسر.", "Uncovering the right shoulder in ihram during tawaf."),
    ("سَعْي", "السَّعْي: المشي والهرولة بين الصفا والمروة سبعة أشواط.", "Walking between Safa and Marwah seven times."),
    ("مِيقَات", "المِيقَات: الموضع أو الزمن المحدد للإحرام بالحج أو العمرة.", "Designated place or time for entering ihram."),
    ("هَدْي", "الهَدْي: ما يُهدى إلى الحرم من بهيمة الأنعام تقرّباً إلى الله.", "Sacrificial livestock brought to the Sacred Sanctuary."),
    ("أُضْحِيَة", "الأُضْحِيَة: ما يُذبح أيام عيد الأضحى تقرّباً إلى الله تعالى.", "Ritual sacrifice offered during Eid al-Adha."),
    ("فِدْيَة", "الفِدْيَة: ما يُدفع من إطعام أو صوم أو ذبح تعويضاً عن مخالفة في حج أو عجز عن صوم.", "Expiatory compensation in fasting or pilgrimage."),
    ("كَفَّارَة", "الكَفَّارَة: ما يُكفِّر الذنب أو يمحو أثر اليمين المخالَفِة من عتق أو إطعام أو صيام.", "Atonement required for broken oaths or specific offenses."),
    ("نَذْر", "النَّذْر: إلزام المسلم نفسه بطاعة لله غير واجبة عليه أصلاً.", "A vow binding oneself to an optional act of devotion."),
    ("صَاع", "الصَّاع: مكيال شرعي يسع أربعة أمداد (نحو 2.5 كجم تقريباً من الطعام).", "A prophetic volume measure equal to four mudds."),
    ("مُدّ", "المُدّ: مكيال يسع ملء كفَّي الرجل المعتدل.", "A volume measure equal to a double-handful."),
    ("وَسْق", "الوَسْق: مكيال يساوي ستين صاعاً.", "A measure equal to sixty sa's."),
    ("رِطْل", "الرِّطْل: معيار وزن أو كيل كان معروفاً عند العرب قديماً.", "A classical unit of weight or capacity."),
    ("دِينَار", "الدِّينَار: عملة ذهبية شرعية وزنها 4.25 غرام تقريباً.", "A classical gold coin."),
    ("دِرْهَم", "الدِّرْهَم: عملة فضية شرعية.", "A classical silver coin."),
    ("قِيرَاط", "القِيرَاط: جزء من الدينار؛ وفي الحديث مقدار عظيم من الأجر مثل جبل أُحد.", "A unit of weight; metaphorically a mountain-sized reward like Uhud."),
    ("نِصَاب", "النِّصَاب: المقدار المحدد شرعاً لوجوب الزكاة في المال.", "Minimum wealth threshold making zakat obligatory."),
    ("رِكاز", "الرِّكَاز: الكنز المدفون في الأرض من عهود الجاهلية.", "Buried treasure from pre-Islamic times."),
    ("مَاشِيَة", "المَاشِيَة: الأنعام من الإبل والبقر والغنم.", "Livestock (camels, cattle, and sheep/goats)."),
    ("شَاة", "الشَّاة: الواحدة من الغنم ضأناً أو ماعزاً.", "A single sheep or goat."),
    ("نَاضِح", "النَّاضِح: البعير الذي يُستقى عليه الماء من الآبار.", "A camel used to carry water for irrigation."),
    ("سَائِمَة", "السَّائِمَة: الأنعام التي ترعى الكلأ المباح أكثر السنة.", "Free-grazing livestock fed primarily on open pasture."),
    ("عُسْر", "العُسْر: الشدة والضيق وقلة ذات اليد.", "Hardship and financial straitness."),
    ("يُسْر", "اليُسْر: السهولة والسعة ورفع الحرج.", "Ease and relief from burden."),
    ("كَظْم", "كَظْم الغيظ: حبسه في النفس ومنع اللسان واليد من إنفاذه.", "Suppressing and restraining one's anger."),
    ("مُفْلِس", "المُفْلِس: من لا مال له، والمفلس الحقيقي في الحديث من يأتي بأعماله وقد ظلم الناس.", "Bankrupt; spiritually, one whose good deeds are taken by those they wronged."),
    ("مُضْغَة", "المُضْغَة: قطعة لحم بقدر ما يُمضغ، والمراد في الحديث القلب.", "A small morsel of flesh; referring to the heart."),
    ("عَلَقَة", "العَلَقَة: قطعة دم جامدة معلّقة في الرحم (أحد أطوار خلق الإنسان).", "A clinging embryonic clot."),
    ("نُطْفَة", "النُّطْفَة: الماء القليل، والمراد أصل خلق الإنسان في أول أطواره.", "A drop of fluid marking the first stage of creation."),
    ("فِطْرَة", "الفِطْرَة: الجبلة السليمة والاستعداد الفطري الذي يولد عليه الإنسان لتوحيد الله.", "The innate pure nature inclined toward recognizing Allah."),
    ("خَضِرَة", "خَضِرَة: ناضرة زاهية تجذب النفس كالحلوى الطازجة.", "Fresh, lush, and alluring."),
    ("سُفْح", "سُفْح أو سُفُوح: أسفل الجبل وميله.", "The foot or lower slope of a mountain."),
    ("أُفُق", "الأُفُق: ناحية السماء ومنتهى البصر بين السماء والأرض.", "The horizon."),
    ("كَفَن", "الكَفَن: الثوب الذي يُلفّ فيه الميت قبل دفنه.", "The burial shroud."),
    ("جِنَازَة", "الجِنَازَة: الميت على النعش أو النعش الذي يُحمل عليه.", "The funeral bier or procession."),
    ("لَحْد", "اللَّحْد: شَقّ يُحفر في جانب القبر من جهة القبلة ليوضع فيه الميت.", "A side niche carved into the qiblah wall of a grave."),
    ("شَقّ", "الشَّقّ: حفرة مستطيلة تُشقّ في وسط قاع القبر للميت.", "A trench dug straight down the center of a grave."),
    ("بَرْزَخ", "البَرْزَخ: الحاجز بين الدنيا والآخرة، أي حياة القبر إلى يوم البعث.", "The intermediate realm between death and resurrection."),
    ("حَوْض", "الحَوْض: نهر ومورد النبي ﷺ يوم القيامة يشرب منه المؤمنون.", "The Prophet's ﷺ blessed basin on Judgment Day."),
    ("صِرَاط", "الصِّرَاط: الجسر المنصوب فوق جهنم يمر عليه الناس يوم القيامة.", "The bridge over Hellfire crossed on Judgment Day."),
    ("شَفَاعَة", "الشَّفَاعَة: التوسّط للغير بجلب خير أو دفع ضرّ، وأعظمها شفاعة النبي ﷺ.", "Intercession on behalf of another; supreme is the Prophet's ﷺ."),
    ("كَوْثَر", "الكَوْثَر: نهر عظيم في الجنة أعطاه الله نبيه ﷺ.", "Al-Kawthar: the abundant river bestowed on the Prophet ﷺ in Paradise."),
    ("فِرْدَوْس", "الفِرْدَوْس: أعلى الجنة وأوسطها، ومنه تتفجّر أنهار الجنة.", "The highest and finest level of Paradise."),
    ("مُعَرَّس", "المُعَرَّس: موضع النزول آخر الليل للراحة في السفر.", "A resting stop late at night during travel."),
    ("إِزَار", "الإِزَار: الثوب الذي يُشدّ على أسفل البدن من الوسط إلى الأسفل.", "Lower waist-wrap garment."),
    ("رِدَاء", "الرِّدَاء: الثوب الذي يُلقى على أعلى البدن والكتفين.", "Upper shoulder wrap garment."),
    ("قَمِيص", "القَمِيص: الثوب المخيط المعروف للرجال والنساء.", "A stitched tunic or shirt."),
    ("جُبَّة", "الجُبَّة: ثوب واسع مشقوق المقدم يُلبس فوق الثياب للدفء.", "A loose outer robe worn for warmth."),
    ("بُرْد", "البُرْد: كساء مخطط يُلتحف به.", "A striped woven cloak."),
    ("خُفّ", "الخُفّ: ما يُلبس في القدم من جلد ونحوه يغطي الكعبين.", "Leather socks covering the ankles."),
    ("عِمَامَة", "العِمَامَة: ما يُلفّ على الرأس من القماش.", "A turban wrapped around the head."),
    ("ثَرِيد", "الثَّرِيد: طعام من الخبز المفتت المبلول بالمرق واللحم.", "Bread soaked in rich meat broth."),
    ("سَوِيق", "السَّوِيق: دقيق الشعير أو القمح المحمّص يُخلط بالماء أو التمر.", "Roasted barley or wheat meal mixed with water or dates."),
    ("خَزِيرَة", "الخَزِيرَة: طعام يُطبخ من اللحم والدقيق والماء.", "A savory stew made of meat and flour."),
    ("حَلْوَاء", "الحَلْوَاء: كل ما عولج بحلاوة كالعسل والتمر.", "Sweet dish made with honey or dates."),
    ("نَبِيذ", "النَّبِيذ: التمر أو الزبيب يُنقع في الماء لتحليته قبل أن يتخمّر.", "Unfermented sweet drink made by soaking dates or raisins in water."),
    ("قَعْب", "القَعْب: قدح ضخم يُشرب فيه اللبن أو الماء.", "A large wooden drinking bowl."),
    ("قِرْبَة", "القِرْبَة: وعاء من جلد يُحفظ فيه الماء.", "A leather waterskin."),
    ("سِقَاء", "السِّقَاء: وعاء الجلد الذي يُحفظ فيه الماء أو اللبن.", "A skin vessel for water or milk."),
    ("غِرَارَة", "الغِرَارَة: كيس كبير من نسيج غليظ يُوضع فيه التمر أو الحب.", "A large woven sack for grain or dates."),
    ("خَاطِر", "الخَاطِر: ما يمرّ بالقلب من فكرة أو هاجس.", "A passing thought or inclination of the heart."),
    ("وَسْوَسَة", "الوَسْوَسَة: إلقاء الشر أو الشك في القلب بخفاء.", "Subtle evil whispering or doubt cast into the heart."),
    ("بَيِّنَة", "البَيِّنَة: الدليل الواضح والحجة القاطعة كالشهود في الخصومة.", "Clear proof or credible testimony in a dispute."),
    ("شُبْهَة", "الشُّبْهَة: الأمر الملتبس الذي لا يتضح حلّه من حرمته للعامة.", "An ambiguous or doubtful matter between lawful and unlawful."),
    ("مُكْرَه", "المُكْرَه: من أُجبر على قول أو فعل بغير رضاه مع تهديد شديد.", "One coerced into an act under severe threat."),
    ("لَقِيط", "اللَّقِيط: الطفل المنبوذ الذي لا يُعرف أهله.", "A foundling child with unknown parents."),
    ("لُقَطَة", "اللُّقَطَة: المال أو الشيء الضائع الذي يجده المرء فيعرّفه سنةً.", "Lost property found and announced for its owner."),
    ("رِبَا", "الرِّبَا: الزيادة المشروطة في القروض أو المبادلات الربوية المحرمة.", "Usury/interest strictly forbidden in Islamic finance."),
    ("غَرَر", "الغَرَر: البيع المجهول العاقبة الذي فيه مخاطرة أو خداع.", "Excessive uncertainty or ambiguity in a sale contract."),
    ("غِشّ", "الغِشّ: إخفاء العيب في السلعة وخداع المشتري.", "Deception or concealing defects in trade."),
    ("احْتِكَار", "الاحْتِكَار: حبس السلعة وقت الحاجة ليرتفع سعرها فيُضارّ الناس.", "Hoarding essential goods to artificially drive up prices."),
    ("شُفْعَة", "الشُّفْعَة: حق الشريك أو الجار في تملّك ما بيع من حصة شريكه بالثمن.", "Right of pre-emption in shared property sales."),
    ("مَهْر", "المَهْر: الصداق الذي يقدّمه الزوج لزوجته عند عقد النكاح.", "Mandatory bridal gift given by the husband."),
    ("وَلِيمَة", "الوَلِيمَة: طعام يُصنع احتفاءً بعقد الزواج والبناء.", "The wedding feast."),
    ("عَقِيقَة", "العَقِيقَة: الذبيحة التي تُذبح شكراً لله عن المولود في يوم سابعه.", "Sacrifice offered in gratitude on the seventh day after a birth."),
    ("نِفَاس", "النِّفَاس: الدم الخارج من المرأة بسبب الولادة.", "Post-natal bleeding."),
    ("مَحْرَم", "المَحْرَم: كل من يحرم نكاحه على المرأة أبداً بنسب أو رضاع أو مصاهرة.", "A close unmarriageable relative who accompanies a woman."),
    ("رَضَاع", "الرَّضَاع: وصول لبن امرأة إلى جوف طفل دون الحولين فتثبت به الحرمة.", "Nursing that establishes foster-kinship."),
    ("حِجْر", "الحِجْر: المنع من التصرّف في المال لمصلحة الصبي أو السفيه، ويطلق على حجر الكعبة.", "Legal restriction on managing wealth; also the semi-circular wall of the Ka'bah."),
    ("وَقْف", "الوَقْف: حبس الأصل وتسبيل المنفعة في وجوه الخير صدقة جارية.", "Charitable endowment dedicated for ongoing benefit."),
    ("وَصِيَّة", "الوَصِيَّة: التبرع المضاف إلى ما بعد الموت في حدود ثلث التركة.", "Bequest taking effect after death (up to one-third of the estate)."),
    ("عَارِيَّة", "العَارِيَّة: إباحة الانتفاع بشيء مباح بلا عوض مع ردّ عينه.", "Lending an item temporarily for free use."),
    ("وَدِيعَة", "الوَدِيعَة: المال الذي يُحفظ لدى الغير أمانةً ليردّه عند الطلب.", "Property entrusted to someone for safekeeping."),
    ("دِيَة", "الدِّيَة: المال الذي يُدفع تعويضاً عن النفس أو الجراح في القتل الخطأ ونحوه.", "Blood-money compensation paid for loss of life or injury."),
    ("قِصَاص", "القِصَاص: معاقبة الجاني بمثل ما فعل في الجنايات العمدية بحكم القضاء.", "Law of equitable judicial retribution."),
    ("بَغْي", "البَغْي: التعدّي والظلم والخروج على الحق.", "Transgression, tyranny, and unjust rebellion."),
    ("مَكْس", "المَكْس: الضريبة الظالمة التي تُؤخذ من التجار والناس بغير حق.", "Unjust levy or tax collected from people."),
    ("رِشْوَة", "الرِّشْوَة: ما يُعطى لإبطال حق أو إحقاق باطل.", "Bribery to pervert justice."),
    ("مَرُوءَة", "المُرُوءَة: كمال الإنسانية ومكارم الأخلاق واجتناب ما يُعاب عرفاً.", "Chivalry, nobility of character, and dignified conduct."),
    ("نَجْوَى", "النَّجْوَى: التحدّث سرّاً بين اثنين دون ثالث مما قد يحزنه.", "Whispered private conversation excluding a third companion."),
    ("تَجَسُّس", "التَّجَسُّس: البحث عن عيوب الناس وعوراتهم وما يخفونه.", "Spying and prying into people's private faults."),
    ("تَحَسُّس", "التَّحَسُّس: تتبّع أخبار الناس والتسمّع لهم بغير إذن.", "Eavesdropping and snooping on others."),
    ("شَمَاتَة", "الشَّمَاتَة: الفرح بمصيبة المسلم وبلائه.", "Gloating over another's misfortune."),
    ("بِشْر", "البِشْر: طلاقة الوجه والابتسام عند لقاء الناس.", "Cheerfulness and a welcoming smile."),
    ("إِيثَار", "الإِيثَار: تفضيل الغير على النفس في الخير والمنفعة مع الحاجة إليه.", "Altruism; preferring others over oneself even when in need."),
    ("حَصُور", "حَصَر أو حَصِر: منع أو عجز؛ وفي القراءة استعصى وتوقف.", "Held back or confined."),
    ("شَزَر", "الشَّزَر: النظر بمؤخر العين غضباً أو إنكاراً.", "Glaring sideways in anger or disapproval."),
    ("مُسَوِّم", "المُسَوِّم: المُعلَّم بعلامة خاصة مميّزة.", "Distinguished with a recognizable mark."),
    ("مُلْقَى", "المُلَقِّي: الذي يناول غيره؛ أو الملقى: المطروح.", "Offered, handed, or cast down."),
    ("سَخْط", "السَّخَط: شدة الغضب وعدم الرضا.", "Deep displeasure and wrath."),
    ("مَقْت", "المَقْت: أشدّ البغض والكره.", "Intense loathing and abhorrence."),
    ("خَشْيَة", "الخَشْيَة: الخوف المقترن بتعظيم الله ومعرفة جلاله.", "Reverent awe of Allah rooted in knowledge."),
    ("وَجَل", "الوَجَل: خوف القلب واضطرابه عند ذكر الله وعظمته.", "Deep trembling awe of the heart when Allah is remembered."),
    ("سَكِينَة", "السَّكِينَة: الطمأنينة والوقار والهدوء الذي ينزله الله في قلوب المؤمنين.", "Divine serenity and calm sent down upon believers' hearts."),
    ("بُشْرَى", "البُشْرَى: الخبر السارّ الذي تظهر آثاره الطيبة على الوجه.", "Glad tidings that brighten the face."),
    ("طُوبَى", "طُوبَى: هناءة وخير دائم، واسم شجرة عظيمة في الجنة.", "Blessedness and everlasting good; also a great tree in Paradise."),
    ("سِدْرَة", "سِدْرَة المنتهى: شجرة عظيمة في السماء السابعة انتهى إليها النبي ﷺ ليلة الإسراء.", "Lote-tree at the utmost boundary visited during the Night Journey."),
    ("مِعْرَاج", "المِعْرَاج: ما يُعرَج به إلى السماوات العلا في ليلة الإسراء والمعراج.", "The ascension to the heavens during the Prophet's ﷺ night journey."),
    ("إِسْرَاء", "الإِسْرَاء: السير ليلاً؛ والمراد رحلة النبي ﷺ من المسجد الحرام إلى المسجد الأقصى.", "The Night Journey from Mecca to Jerusalem."),
    ("غَسَق", "الغَسَق: أول ظلام الليل واختلاط الضوء بالظلمة.", "The onset of night's darkness at dusk."),
    ("فَلَق", "الفَلَق: الصبح حين ينشقّ ضوؤه من ظلام الليل.", "Daybreak splitting through the night."),
    ("قَائِلَة", "القَائِلَة: النوم أو الاستراحة وقت الظهيرة.", "A brief midday rest or nap."),
    ("هَجِير", "الهَجِير: شدة حرّ منتصف النهار.", "The intense heat of midday."),
    ("غُدُوّ", "الغُدُوّ: أول النهار وما بين الفجر وطلوع الشمس.", "Early morning."),
    ("رَوَاح", "الرَّوَاح: السير أو الرجوع بعد زوال الشمس إلى الليل.", "Going out or returning in the afternoon/evening."),
    ("بَرْد", "البَرْدَان: الفجر والعصر للطف هوائهما.", "The two cool times of day: Fajr and Asr."),
    ("أَصِيل", "الأَصِيل: الوقت بين العصر والمغرب.", "Late afternoon before sunset."),
    ("شَفَق", "الشَّفَق: الحُمرة الباقية في الأفق بعد غروب الشمس.", "The twilight glow remaining after sunset."),
    ("زَوَال", "الزَّوَال: ميل الشمس عن وسط السماء وهو أول وقت صلاة الظهر.", "When the sun passes its zenith, marking the start of Dhuhr."),
    ("قَلِيب", "القَلِيب: البئر القديمة قبل أن تُطوى بالحجارة.", "An ancient unlined well."),
    ("نَزْع", "النَّزْع: شدة الاحتضار وخروج الروح.", "The final agony of death as the soul departs."),
    ("مَلَائِكَة", "المَلَائِكَة: مخلوقات نورانية كريمة لا يعصون الله ما أمرهم.", "Angels, noble beings of light who obey Allah completely."),
    ("تَوَاضُع", "التَّوَاضُع: خفض الجناح والابتعاد عن الكِبْر والزهو بالنفس.", "Humility and freedom from arrogance."),
    ("كِبْر", "الكِبْر: بَطَر الحق وغَمْط الناس (ردّ الحق واحتقار الخلق).", "Arrogance: rejecting truth and looking down on people."),
    ("عُجْب", "العُجْب: إعجاب المرء بنفسه وعمله ونسيان فضل الله عليه.", "Self-conceit while forgetting Allah's grace."),
    ("حَسَد", "الحَسَد: تمنّي زوال النعمة عن الغير.", "Envy: wishing another's blessing to vanish."),
    ("غِبْطَة", "الغِبْطَة: تمنّي مثل ما عند الغير من الخير دون تمنّي زواله عنه.", "Admiration: desiring a similar blessing without wishing the other to lose it."),
    ("سَخَاء", "السَّخَاء: الجود والكرم وطيب النفس بالبذل والعطاء.", "Generosity and open-hearted giving."),
    ("بُخْل", "البُخْل: منع الحق الواجب والإمساك عن الإنفاق في وجوه الخير.", "Miserliness and withholding what is due."),
    ("شُحّ", "الشُّحّ: أشدّ البخل مع الحرص على ما في أيدي الناس.", "Extreme greed combined with miserliness."),
    ("حَجَّام", "الحَجَّام: من يُجري الحجامة للتداوي.", "A cupper who performs therapeutic cupping."),
    ("حِجَامَة", "الحِجَامَة: استخراج الدم الفاسد من الجلد للتداوي على هدي السنة.", "Prophetic cupping therapy."),
    ("سِنَام", "سِنَام: أعلى ظهر البعير؛ وفي الحديث «ذِروة سنام الإسلام» أي أعلاه.", "Peak or summit (lit. a camel's hump)."),
    ("قُدُس", "القُدُس: الطهارة والتنزيه؛ ومنه «روح القدس» وهو جبريل عليه السلام.", "Sanctity and purity; Ruh al-Qudus refers to Archangel Gabriel."),
    ("رُوح", "الرُّوح: سرّ الحياة؛ ويُطلق في الحديث على جبريل أو القرآن أحياناً.", "Spirit; sometimes referring to Gabriel or revelation."),
    ("يَقِين", "اليَقِين: العلم الجازم الذي لا يخالطه شكّ.", "Unshakeable certainty free of doubt."),
    ("تَوَكُّل", "التَّوَكُّل: صدق اعتماد القلب على الله مع الأخذ بالأسباب المشروعة.", "Heartfelt reliance on Allah while taking lawful means."),
    ("مَجْلِس", "المَجْلِس: مكان الجلوس والاجتماع؛ و«المجالس بالأمانة» أي حفظ أسرارها.", "A gathering; its private words are a trust."),
    ("صَمْت", "الصَّمْت: الإمساك عن الكلام إلا بما ينفع وخير.", "Restrained silence except for beneficial speech."),
    ("هَمّ", "الهَمّ: القلق والانشغال بأمر متوقع في المستقبل.", "Anxiety about what is yet to come."),
    ("غَمّ", "الغَمّ: الكرب والضيق الثقيل في الصدر.", "Deep distress and heaviness of chest."),
    ("نَصَب", "النَّصَب: التعب والإرهاق البدني.", "Physical fatigue and exhaustion."),
    ("وَصَب", "الوَصَب: المرض الدائم والألم الملازم للبدن.", "Persistent illness or lingering pain."),
    ("شَوْكَة", "الشَّوْكَة: حتى الشوكة الصغيرة يُثاب المؤمن على ألمها إذا احتسب.", "Even a tiny thorn prick brings reward when endured patiently."),
    ("سَقَم", "السَّقَم: المرض والضعف في الجسد.", "Sickness and bodily frailty."),
    ("عَافِيَة", "العَافِيَة: السلامة من الأسقام والفتن والبلاء في الدين والدنيا.", "Well-being and protection from trials in faith and body."),
    ("مَأْثُور", "المَأْثُور: المنقول والمتوارث عن النبي ﷺ أو السلف الصالح.", "Transmitted from the Prophet ﷺ or the early righteous."),
    ("فَتْوَى", "الفَتْوَى: بيان الحكم الشرعي في مسألة معينة.", "A scholarly legal ruling on a question."),
    ("إِمَام", "الإِمَام: القدوة ومن يؤمّ الناس في الصلاة أو يقود أمرهم.", "Prayer leader or guiding scholar/authority."),
    ("سُنَّة", "السُّنَّة: هدي النبي ﷺ وطريقته من قول أو فعل أو تقرير.", "The Prophetic way of sayings, actions, and approvals."),
    ("بِدْعَة", "البِدْعَة: ما أُحدث في الدين مما ليس له أصل في الشرع.", "An unwarranted innovation introduced into religion."),
    ("حَلَال", "الحَلَال: ما أذن الشرع في فعله أو أكله وطيّبه.", "What is lawful and permissible in Islam."),
    ("حَرَام", "الحَرَام: ما نهى الشرع عنه نهياً جازماً ويعاقب على فعله.", "What is strictly forbidden in Islam."),
    ("مَكْرُوه", "المَكْرُوه: ما يُثاب على تركه امتثالاً ولا يُعاقَب على فعله.", "Disliked; avoiding it earns reward."),
    ("خَمْر", "الخَمْر: كل مسكر يُغطي العقل ويُذهبه.", "Any intoxicant that clouds the mind."),
    ("إِثْم", "الإِثْم: ما حاك في الصدر وكرهتَ أن يطّلع عليه الناس.", "Sin: that which troubles the conscience and one hides from others."),
    ("بِرّ", "البِرّ: اسم جامع لكل خصال الخير والطاعة وحسن الخلق.", "Righteousness encompassing all goodness and noble character."),
    ("صِلَة", "صِلَة الرَّحِم: الإحسان إلى الأقارب بالزيارة والنفقة والسؤال والكلام الطيب.", "Upholding family ties through care, visits, and kindness."),
    ("قَطِيعَة", "قَطِيعَة الرَّحِم: هجر الأقارب ومنع الإحسان إليهم بغير عذر شرعي.", "Severing family ties unjustly."),
    ("بَصِيرَة", "البَصِيرَة: نور في القلب يُبصر به المؤمن الحق من الباطل.", "Spiritual insight distinguishing truth from falsehood."),
    ("تَدَبُّر", "التَّدَبُّر: التأمل العميق في عواقب الأمور ومعاني آيات الله.", "Deep reflection on meanings and outcomes."),
    ("نَفَاق", "النِّفَاق: إظهار الإيمان والخير وإبطان الكفر أو الشر.", "Hypocrisy: displaying good while concealing malice or disbelief."),
    ("رِيَاء", "الرِّيَاء: فعل العبادة ليراها الناس ويمدحوا صاحبها لا خالصاً لله.", "Showing off in worship to seek human praise."),
    ("سُمْعَة", "السُّمْعَة: العمل ليسمع به الناس ويثنوا على صاحبه.", "Acting so others hear of it and offer praise."),
    ("تَسْبِيح", "التَّسْبِيح: تنزيه الله تعالى عن كل نقص وعيب بقول «سبحان الله».", "Glorifying Allah as free of all imperfection."),
    ("تَحْمِيد", "التَّحْمِيد: الثناء على الله بنعمه وكماله بقول «الحمد لله».", "Praising and thanking Allah."),
    ("تَهْلِيل", "التَّهْلِيل: توحيد الله بقول «لا إله إلا الله».", "Declaring Allah's oneness: La ilaha illallah."),
    ("تَكْبِير", "التَّكْبِير: تعظيم الله بقول «الله أكبر».", "Proclaiming Allah's greatness: Allahu Akbar."),
    ("خَطِيئَة", "الخَطِيئَة: الذنب والمعصية التي تُوقع صاحبها في الإثم.", "A sin or transgression."),
    ("زَلَّة", "الزَّلَّة: السقطة غير المقصودة في القول أو العمل.", "An unintentional slip in word or deed."),
    ("هَفْوَة", "الهَفْوَة: السقطة العابرة والخطأ اليسير.", "A fleeting lapse or minor mistake."),
    ("كَبِيرَة", "الكَبِيرَة: الذنب العظيم الذي ورد فيه حدّ أو وعيد شديد.", "A major sin carrying severe warning or legal penalty."),
    ("صَغِيرَة", "الصَّغِيرَة: الذنب دون الكبيرة وتُكفّره الطاعات والصلوات.", "A minor sin expiated by prayers and good deeds."),
    ("لَمَم", "اللَّمَم: صغار الذنوب التي يُغفر لصاحبها باجتناب الكبائر.", "Minor lapses forgiven when major sins are avoided."),
    ("تُقَى", "التُّقَى والتَّقْوَى: أن تجعل بينك وبين عذاب الله وقاية بفعل أوامره واجتناب نواهيه.", "God-consciousness: shielding oneself through obedience."),
    ("مَلَأ", "المَلَأ الأعلى: الملائكة المقرّبون في السماوات.", "The exalted heavenly assembly of angels."),
    ("سَمَاوِيّ", "أمر سماوي: من عند الله تعالى.", "Heavenly, divine."),
    ("بَطَر", "بَطَر الحق: ردّه وجحده تكبّراً واستعلاءً.", "Disdainfully rejecting the truth."),
    ("غَمْط", "غَمْط الناس: احتقارهم والازدراء بهم.", "Looking down upon and belittling people."),
    ("مُتَّقِي", "المُتَّقِي: من اتقى الله فامتثل أمره واجتنب نهيه.", "One possessing taqwa (God-consciousness)."),
    ("شَهِيد", "الشَّهِيد: من قُتل في سبيل الله أو مات على أحوال الشهادة التي بشّر بها النبي ﷺ.", "A martyr honored by Allah."),
    ("غَارِم", "الغَارِم: من أثقلته الديون في غير معصية فأُعطي من الزكاة.", "A debtor burdened by lawful obligations."),
    ("مُؤَلَّفَة", "المُؤَلَّفَة قلوبهم: من يُرجى إسلامهم أو تثبيت قلوبهم بالعطاء.", "Those whose hearts are reconciled toward Islam."),
    ("عَابِر", "عابر السبيل أو ابن السبيل: المسافر المنقطع عن ماله وبلده.", "A stranded traveler far from home and resources."),
    ("مُرَابَطَة", "المُرَابَطَة والرِّبَاط: الإقامة لحراسة الثغور أو انتظار الصلاة بعد الصلاة.", "Standing guard in devotion; also awaiting one prayer after another."),
    ("كَثِير", "النَّفَل: الطاعة الزائدة على الفريضة يتقرب بها العبد.", "Voluntary supererogatory act of devotion."),
    ("سِوَاک", "السِّوَاك: عود الأراك يُطهَّر به الفم والأسنان اتباعاً للسنة.", "The miswak twig used to clean the mouth and teeth."),
    ("تَصَفُّح", "تَبَسُّم: إظهار السرور والبشاشة بلطف.", "Gentle smiling."),
    ("غَضّ", "غَضّ البصر: كفّه عن النظر إلى المحارم.", "Lowering the gaze from what is unlawful."),
    ("مِشْكَاة", "المِشْكَاة: الكُوّة غير النافذة في الجدار يُوضع فيها المصباح.", "A wall niche that holds a lamp."),
    ("زَمْزَم", "زَمْزَم: البئر المباركة في المسجد الحرام بمكة، ماؤها شفاء وطعام طعم.", "The blessed well of Zamzam in Mecca."),
    ("أَذَان", "الأَذَان: الإعلام بدخول وقت الصلاة بألفاظ مخصوصة.", "The prescribed call announcing the time for prayer."),
    ("إِقَامَة", "الإِقَامَة: الإعلام بالشروع في أداء الصلاة المفروضة.", "The second call signaling the immediate start of obligatory prayer."),
    ("مُنَافِق", "المُنَافِق: من يظهر خلاف ما يبطن من الكفر أو الغدر.", "A hypocrite displaying faith while hiding treachery or disbelief."),
    ("تَجَوُّز", "التَّجَوُّز في الصلاة: التخفيف فيها مع إتمام أركانها رحمةً بالمأمومين.", "Shortening prayer thoughtfully while keeping all essentials complete."),
    ("مَوْعِظَة", "المَوْعِظَة: التذكير بالخير والترغيب والترهيب بأسلوب مؤثر يرقق القلب.", "Heartfelt admonition and reminder of goodness."),
    ("مَنَاسِك", "المَنَاسِك: شعائر الحج والعمرة وأعمالها المشروعة.", "The prescribed rites of Hajj and Umrah."),
    ("تَشَمِيت", "تَشْمِيت العاطس: قولك له «يرحمك الله» إذا حمد الله بعد العطاس.", "Saying 'Yarhamukallah' to one who sneezes and praises Allah."),
    ("نَوَافِل", "النَّوَافِل: العبادات المستحبة الزائدة عن الفرائض.", "Optional acts of worship beyond the obligatory duties."),
    ("عَوْرَة", "العَوْرَة: ما يجب ستره من بدن الإنسان شرعاً.", "Parts of the body that must be covered in Islam."),
    ("خِمَار", "الخِمَار: ما تغطي به المرأة رأسها وعنقها.", "A headscarf covering the head and neck."),
    ("جِلْبَاب", "الجِلْبَاب: ثوب واسع فضفاض يُستر به البدن فوق الثياب.", "A loose outer cloak or garment."),
    ("تَرَاصّ", "تَرَاصُّ الصفوف: تقارب المصلين وتلاحمهم في الصف دون فرج.", "Standing close together in aligned prayer rows."),
    ("سُتْرَة", "السُّتْرَة: ما يضعه المصلي أمامه كحاجز يُصلّي إليه ليمنع المرور بين يديه.", "A marker placed before a praying person."),
    ("مَسْجِد", "المَسْجِد: بيت الله المخصّص للصلاة والذكر وتعلّم العلم.", "Mosque; house of worship and learning."),
    ("قِبْلَة", "القِبْلَة: الجهة التي يتوجه إليها المسلمون في صلاتهم وهي الكعبة المشرفة.", "The direction of prayer facing the Ka'bah in Mecca."),
    ("إِحْسَان", "الإِحْسَان: أن تعبد الله كأنك تراه فإن لم تكن تراه فإنه يراك.", "Spiritual excellence: worshipping Allah as though you see Him."),
    ("سَدَاد", "السَّدَاد: الاستقامة وإصابة الصواب في القول والعمل.", "Steadfastness and hitting the mark of truth in word and deed."),
    ("مُقَارَبَة", "المُقَارَبَة: القصد والاعتدال ومحاولة بلوغ الكمال دون غلو.", "Moderation and striving steadily without excess."),
    ("فَتْنَة", "الفِتْنَة: الاختبار والابتلاء، أو ما يصدّ عن الدين ويوقع في الضلال والفرقة.", "Trial, test, or upheaval that puts faith to the test."),
    ("مِحْنَة", "المِحْنَة: الشدة والبلاء العظيم الذي يمتحن صبر المؤمن وثباته.", "A severe ordeal testing patience and conviction."),
    ("ضَعِيف", "المستضعفون: أهل الضعف والحاجة ممن لا ناصر لهم إلا الله.", "The vulnerable and oppressed."),
    ("مِسْكِين", "المِسْكِين: الفقير الذي لا يجد ما يكفيه لحاجاته الأساسية.", "A needy person lacking basic sufficiency."),
    ("يَتِيم", "اليَتِيم: الطفل الصغير الذي فقد أباه قبل البلوغ.", "A child whose father passed away before maturity."),
    ("أَرْمَلَة", "الأَرْمَلَة: المرأة التي مات زوجها.", "A widow whose husband has passed away."),
    ("مَجْمُوع", "شُفْيَة: الشفاء من المرض والأذى.", "Healing and recovery."),
    ("تَأْوِيل", "التَّأْوِيل: التفسير وبيان المراد الحقيقي للرؤيا أو النص.", "Interpretation of a dream or deeper meaning of a text."),
    ("مَعْرُوف", "المَعْرُوف: كل فعل حسن يقبله الشرع والعقل السليم.", "Every righteous, recognized good deed."),
    ("مُنْكَر", "المُنْكَر: كل فعل أو قول قبيح ينكره الشرع والفطرة السليمة.", "Every evil or wrongdoing condemned by sacred law."),
    ("أَرْبَاب", "الرَّبّ: المالك والسيد المصلح؛ وبإطلاقه لا يكون إلا لله تعالى.", "Lord, Sustainer, and Master (Allah alone when used unqualified)."),
    ("ذُو الجَلَال", "ذو الجلال والإكرام: المتصف بالعظمة والكبرياء والفضل والإحسان.", "Possessor of Majesty and Honor (Allah)."),
    ("تَوَسُّل", "الوَسِيلَة: منزلة رفيعة في الجنة لا تنبغي إلا لعبدٍ، وهي لرسول الله ﷺ.", "The highest station in Paradise reserved for the Prophet ﷺ."),
    ("مَقَام", "المَقَام المحمود: منزلة الشفاعة العظمى للنبي ﷺ يوم القيامة.", "The Praised Station of supreme intercession."),
    ("حَشْر", "الحَشْر: جمع الخلائق يوم القيامة للحساب والجزاء.", "The gathering of all creation on Judgment Day."),
    ("نُشُور", "النُّشُور: بعث الموتى وإحياؤهم من قبورهم يوم القيامة.", "The resurrection of the dead from their graves."),
    ("بَعْث", "البَعْث: إحياء الموتى وإخراجهم للحساب والجزاء.", "Raising the dead back to life for reckoning."),
    ("عَذَاب", "عَذَاب القبر: ما يصيب الكافر أو العاصي في برزخه قبل القيامة.", "The chastisement of the grave prior to resurrection."),
    ("نَعِيم", "نَعِيم القبر: ما يناله المؤمن في قبره من الراحة والروح والريحان.", "The bliss and comfort granted to believers in the grave."),
    ("خُلُود", "الخُلُود: البقاء الأبدي الدائم الذي لا انقطاع له.", "Eternal, unending existence."),
    ("وَعْد", "الوَعْد: ما وعد الله به المؤمنين من الثواب والجنة والتمكين.", "Allah's true promise of reward and Paradise."),
    ("وَعِيد", "الوَعِيد: ما توعّد الله به الكافرين والعصاة من العقاب.", "Allah's stern warning of punishment."),
    ("شَرِيعَة", "الشَّرِيعَة: ما شرعه الله لعباده من العقائد والعبادات والأحكام والأخلاق.", "The sacred revealed law and guidance of Islam."),
    ("مَقْدِس", "بيت المقدس: المسجد الأقصى بالقدس الشريف، أولى القبلتين وثالث الحرمين.", "Jerusalem / Al-Aqsa Mosque, the third holiest sanctuary."),
    ("مُعَاوَنَة", "المُسَارَعَة في الخيرات: المبادرة إلى الطاعات دون تسويف.", "Hastening toward good deeds without delay."),
    ("تَسْوِيف", "التَّسْوِيف: تأجيل التوبة والطاعة بقول «سوف أفعل».", "Procrastination in repentance and good deeds."),
    ("غَفْلَة", "الغَفْلَة: سهو القلب عن ذكر الله والدار الآخرة.", "Heedlessness of Allah and the Hereafter."),
    ("صَفْح", "الصَّفْح: ترك اللوم والتأنيب بعد العفو وطيّ صفحة الإساءة.", "Gracious overlooking of faults even after forgiveness."),
    ("عَفْو", "العَفْو: التجاوز عن الذنب وترك العقوبة مع القدرة عليها.", "Pardoning and foregoing punishment when able to retaliate."),
    ("حِصْن", "الحِصْن الحصين: ما يُحتمى به من الشر والشيطان كالأذكار.", "A fortified shield of spiritual protection."),
    ("وِقَايَة", "الوِقَايَة: الحماية والحفظ مما يؤذي أو يُهلك.", "Protection and safeguard from harm."),
    ("كَنَف", "كَنَف الله: رحمته وحفظه ورعايته الشاملة لعبده المؤمن.", "Allah's protective care and mercy."),
    ("تَثْبِيت", "التَّثْبِيت: تقوية القلب وإلهامه الصواب عند الفتن والسؤال.", "Steadfastness granted to the heart during trials."),
    ("قُدْسِيّ", "الحديث القدسي: ما أضافه النبي ﷺ إلى ربه تعالى من المعاني الربانية.", "A sacred narration relayed by the Prophet ﷺ from Allah."),
    ("حَافِظ", "الحَافِظ: العالم المتقن للحديث سنداً ومتناً، وتُطلق على الله بمعنى الرقيب الحامي.", "A master scholar of hadith; as Allah's Name, the All-Preserving Guardian."),
    ("صَحَابِيّ", "الصَّحَابِيّ: من لقي النبي ﷺ مؤمناً به ومات على الإسلام.", "A Companion who met the Prophet ﷺ in faith and died a Muslim."),
    ("تَابِعِيّ", "التَّابِعِيّ: من لقي صحابياً مؤمناً بالنبي ﷺ ومات على الإسلام.", "A Successor from the generation that studied under the Companions."),
    ("سَنَد", "السَّنَد: سلسلة الرواة الموصِّلة إلى متن الحديث.", "The chain of narrators transmitting a hadith."),
    ("مَتْن", "المَتْن: كلام النبي ﷺ أو النص الأصلي الذي ينتهي إليه السند.", "The actual text or body of the hadith."),
    ("إِجْمَاع", "الإِجْمَاع: اتفاق مجتهدي الأمة في عصرٍ على حكم شرعي.", "Scholarly consensus on a legal ruling."),
    ("مُتَّفَق", "مُتَّفَقٌ عليه: ما أخرجه الإمامان البخاري ومسلم معاً في صحيحيهما.", "Agreed upon: narrated by both Bukhari and Muslim."),
]
