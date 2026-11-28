<!-- Джерело: Croatia_survival_UPDATED.docx (ТЗ). Розділи збережені з оригінальною нумерацією. Редагуйте тут — це тепер джерело правди. -->

# Контент: якість, статуси, версії

Pipeline перевірки контенту, статуси, версіонування, Content Definition of Done, перший контент-пакет.

## 64. Content Quality Pipeline

No AI-generated content goes directly to production.

AI generation → Schema validation → Linguistic validation → CEFR validation → Ukrainian validation → Consistency validation

↓

Review → Publish

## 65. Content Status

- DRAFT
- AI_GENERATED
- AUTO_VALIDATED
- NEEDS_REVIEW
- APPROVED
- PUBLISHED
- DEPRECATED

## 66. Content Versioning

Every learning object has:

- id
- version
- created_at
- updated_at
- author
- review_status
- source
- change_reason

## 95. Content Definition of Done

- ✓ vocabulary validated
- ✓ translation validated
- ✓ grammar validated
- ✓ examples validated
- ✓ CEFR appropriate
- ✓ audio available
- ✓ exercise answer verified
- ✓ distractors verified
- ✓ references valid
- ✓ no unsupported vocabulary

## 106. First Content Package

Before generating thousands of lessons:

- A0
- Module 1
- 10 lessons
- ~50 lexical concepts
- ~100 exercises
- 10 dialogues
- audio
- SRS
- speaking
- mini assessment

This package must be tested on real users.

---

# Реалізація в БД (M2 + M3, 2026-10-12)

**Статуси.** У `lexemes`, `phrases`, `conversations`, `lessons`, `units`, `modules`, `levels`, `grammar_topics`, `exercises`:
- поле `status` обов'язкове, CHECK на 7 статусів §65;
- за замовчуванням: нове слово — `AI_GENERATED`, діалог / фраза / урок / вправа — `DRAFT`;
- наявні рядки не змінювались (що було `PUBLISHED`, лишилось).

**Хто що бачить (RLS):**
- гість і користувач — лише `PUBLISHED`. Репліки, кроки уроку, правила граматики видно, коли опубліковано «батька» (діалог, урок, тему);
- адмін (`app_admins`, функція `is_admin()`) бачить усе, додає й змінює. **Видаляти контент через застосунок не може ніхто** — замість видалення `DEPRECATED`.

**Простежуваність (§66):**
- `lexemes.source`, `updated_at`, `published_at` (також у `phrases`, `conversations`, `lessons`);
- тригер `content_touch` сам оновлює `updated_at` і ставить `published_at` при публікації.

**Журнали (лише адмін, append-only):**
- `content_reviews` — кожна перевірка: що, з якого статусу в який, вердикт (`approved` / `changes_requested` / `rejected` / `auto_passed` / `auto_failed`), хто (`human` / `ai` / `script`), знахідки (`findings`), нотатки;
- `content_versions` — знімок попередньої версії (`payload`) з причиною зміни.

**Шлях AI-контенту до користувача:**
1. Генерація батчем (skill `croatian-lexeme-batch`) → рядки `AI_GENERATED`, `source` = назва батчу.
2. Автоперевірка скриптом (діакритики, дублікати, заглушки) → `AUTO_VALIDATED` + запис у `content_reviews` (`reviewer_kind = 'script'`).
3. Лінгвістична перевірка (skill `croatian-content-review`) → `NEEDS_REVIEW` (є зауваження) або `APPROVED` + запис у `content_reviews`.
4. Рішення власника → `PUBLISHED` (SQL-файл у PR → «Apply SQL» після мержу й Approve, або, пізніше, кнопка в адмінці).

Слово, яке власник додає вручну в адмінці, одразу `PUBLISHED` (`source = 'admin_manual'`): це не AI-контент.

**Виняток — програми A0 і A1 як бета (рішення власника 2026-10-12, розширення A0 і A1 — 2026-10-13):** уроки, діалоги, вправи і граматика з пакетів `curriculum_a0_v1`, `curriculum_a0_v2`, `curriculum_a0_v3`, `curriculum_a1_v1` і `curriculum_a1_v2` опубліковано одразу (`PUBLISHED`) після автоперевірок генератора і AI-перевірки. У `content_reviews` записано `verdict = 'auto_passed'`, `reviewer_kind = 'ai'`, нотатка «Бета…». Перевірка носієм іде вже після публікації; після неї додається запис `reviewer_kind = 'human'`. Так само як бета опубліковано **каталог типових помилок** (`linguistic_errors`, пакет `interference_v1`, 74 записи, A0–A2) і **тексти для читання A1** (`reading_texts`, пакет `reading_a1_v1`, 40 текстів) — 2026-10-14, за аналогією з уроками; підтвердження власника — відкрите рішення в `PROJECT_STATE.md` (у генераторах `gen_interference.py` і `gen_reading.py` є перемикач `STATUS`). Обидва батчі не перезаписують наявні коди (`on conflict (code) do nothing`); зміни до вже опублікованих текстів — окремим пакетом із знімком у `content_versions` (перший такий — `20261015_reading_a1_grammar.sql`: граматичні підказки й точніші леми у словничку; написано одним блоком `do $…$`, бо SQL Editor не тримає тимчасові таблиці до кінця файлу — так само робимо наступні такі пакети); `content_reviews` / `content_versions` приймають `entity_type` `linguistic_error` і `reading_text` (M14, M15). Вивіски й тексти **A0** (`reading_a0_v1`, 2026-10-15) — бета, як уроки A0 (`PUBLISHED`); тексти **A2** (`reading_a2_v1`) — `DRAFT`, публікує власник файлом `20261015_reading_a2_publish.sql` (запис рішення — `content_reviews`, `reviewer_kind = 'human'`). Для нового контенту (A2 і далі) знову діє звичайний шлях — спершу перевірка, потім публікація, — якщо власник не вирішить інакше (у генераторі A1 для цього є перемикач `STATUS`). **A2 — бета** (рішення власника 2026-11-12: «Уроки рівня A2 публікувати одразу як бету»): уроки, слова, діалоги, вправи, граматика, тексти й перевірки A2 — `PUBLISHED` одразу, як A0 / A1; носій перевіряє після. **B1 — бета** (рішення власника 2026-11-13: «Бета одразу, як A0–A2»), так само модулі «Сленг» і «18+»; для B2 — звичайний шлях, поки власник не вирішить інакше.

# Генерація програми (уроки, 2026-10-12)

- **Дані** — Python-файл (`scripts/curriculum_a0_data.py`): модулі, юніти, уроки (цілі, діалог, слова зі словника, граматика, вправи), граматичні теми з правилами.
- **Генератор** (`scripts/gen_curriculum_a0.py`) спершу перевіряє дані і зупиняється з помилкою, якщо:
  - у хорватському тексті є кирилиця, а в українському її немає;
  - ситуації діалогу немає в `lib/situations.ts`;
  - в уроці немає діалогу, слів або трьох вправ;
  - у «встав слово» варіанти повторюються;
  - у «склади речення» / «аудіюванні» слова повторюються (`LessonView` такого не підтримує).
- **SQL** (`supabase/data_fixes/…`):
  - id детерміновані — повторний запуск нічого не дублює;
  - наявні рядки не змінюються;
  - слово, якого немає в словнику (або воно не опубліковане), зупиняє весь скрипт;
  - у кінці самоперевірка кількості.
- **Звіт перевірки** — `content/reviews/<дата>_<пакет>.md`; тест — `supabase/tests/curriculum.test.sql`.
- Наступні рівні (A1…) — той самий підхід: новий файл даних + генератор, модулі вже є в БД як DRAFT і публікуються разом з уроками.

## Розширення уроків (curriculum_a0_v2, 2026-10-13)

- **Дані** `scripts/curriculum_a0_v2_data.py`: на кожен урок — додаткові слова, друга сцена діалогу, «склади», «аудіювання», 2 фрази «скажіть уголос»; нові слова; виправлення перекладів.
- **Знімок бази** `scripts/curriculum_a0_v2_snapshot.json`: слова уроків v1 і їхні переклади. З нього генератор будує вправи на слова — тексти відомі заздалегідь і потрапляють у звіт.
- **Генератор** `scripts/gen_curriculum_a0_v2.py` (`--review` — таблиця всіх вправ на слова). Крім перевірок v1, зупиняється, якщо:
  - слова немає ні в знімку, ні серед нових;
  - в уроці не 8–12 слів;
  - «аудіювання» не з другої сцени;
  - для вправи на слова бракує 3 хибних варіантів.

  Хибні варіанти не перетинаються за змістом із правильним (спільне слово в перекладі, синоніми); слова з однаковим перекладом не бувають відповіддю.
- **Зміна опублікованого перекладу:** стара версія рядка → `content_versions`, запис у `content_reviews`. Зміна застосовується, лише якщо в базі ще старий переклад.
- **Програма A1** (`scripts/gen_curriculum_a1.py`) — той самий підхід, але одразу в повній структурі уроку. Додатково:
  - граматичні теми каркаса отримують правила й публікуються;
  - модулі каркаса — опис і юніт;
  - вправа «вставте слово» — на граматику уроку;
  - можна виправити регістр леми (`LEMMA_FIXES`, стара версія — у `content_versions`).
- **Спільний модуль** `scripts/full_lessons.py` (2026-10-13): клас `Course` — перевірка повного уроку, вправи на слова (хибні варіанти, неоднозначні слова, `NO_VOCAB_EXERCISE`), SQL уроку з перевіркою зайнятого місця, записи `content_reviews`. На ньому працюють `gen_curriculum_a1.py` і `gen_curriculum_a0_v3.py`. Новий рівень (A2) — новий файл даних + короткий генератор поверх `Course`.
- **Доповнення рівня** (`scripts/gen_curriculum_a0_v3.py`, 2026-10-13): нові уроки стають у свій модуль, назви всіх уроків рівня перенумеровуються наскрізно (стара назва → `content_versions`); нова граматична тема; виправлення перекладів (`TRANSLATION_FIXES`) і лем (`LEMMA_FIXES`). Кожне нове слово перед додаванням звіряється з робочою базою (є / немає / інший переклад) — знімок `scripts/curriculum_a0_v3_snapshot.json`.
- **Розмір SQL:** з 2026-11-07 файли запускає workflow «Apply SQL» (psql, обмеження SQL Editor немає), але частини лишаються зручними для рев'ю і відкату; раніше SQL Editor не приймав великі запити («Query is too large»; 1 МБ — ні, 366 КБ — так). Тримаємо файл ≤ ~300 КБ: уроки — коротким записом (`Course.lesson_sql(compact=True)` + `HELPERS_SQL`, тимчасові функції `pg_temp`), великий пакет — кількома частинами, кожна в одній транзакції з власною самоперевіркою, наступна частина перевіряє, що попередню запущено. Тексти блоків уроків осідають у статистиці запитів Supabase і їдять Disk IO — «Apply SQL» очищає її після запуску (2026-11-13, `docs/SQL_AUTOMATION.md`), формат пакетів через це не змінюється.
- **Доповнення рівня частинами** (`scripts/gen_curriculum_a1_v2.py`, 2026-10-13): `PARTS` у файлі даних ділить нові уроки на файли по 10; кожна частина несе лише свої нові слова й виправлення, сама перенумеровує назви всіх уроків рівня (за модулем і місцем) і перевіряє себе. Нові слова уроків не повторюють слова наявних уроків рівня (генератор зупиняється).
- **Якщо переклад слова змінять пізніше**, вправи на це слово треба перегенерувати: оновити знімок і запустити генератор. Нові id вправ не з'являться — зміниться лише текст.

# Формат SQL-батчів лексем (перенесено з CLAUDE.md 2026-10-19)

```sql
insert into public.lexemes (
  lemma, normalized, ukrainian_translation, part_of_speech, cefr,
  frequency_rank, frequency_score, vocabulary_type, forms, examples, ukrainian_interference
) values
  ('kutlača', 'kutlaca', 'ополоник', 'noun', 'A1', 5005, 7.5, 'core',
   '{"gender": "f"}'::jsonb, '["Uzmi kutlaču i nalij juhu."]'::jsonb, null)
on conflict (lower(lemma)) do update set ...
where (public.lexemes.cefr = '<рівень батчу>' or public.lexemes.cefr is null)
  and public.lexemes.status <> 'PUBLISHED';
```

- `vocabulary_type` — тільки `core`, `function_word`, `formulaic`, `collocation`, `chunk` (CHECK у БД).
- **Граматичні поля (з 2026-10-21):** `part_of_speech` — лише `noun`, `verb`, `adjective`, `adverb`, `pronoun`, `preposition`, `conjunction`, `particle`, `interjection`, `number` (і порядкові), `phrase` (кілька слів); не `word` / `chunk` / `formulaic` — це `vocabulary_type`. Іменник — `forms.gender`: `m` / `f` / `n` / `m_pl` / `f_pl` / `n_pl`; дієслово — `forms.aspect`: `ipfv` / `pfv` / `biasp`. `normalized` = `normalizeCroatian(lemma)` (č ć → c, đ → d, š → s, ž → z). Перевіряє тест `supabase/tests/lexemes_grammar_fields.test.sql`.
- **Приклади (з 2026-10-21):** `examples` — масив хорватських речень (з великої літери, у кінці . ! ?, 8–110 символів), у кожному — саме це слово; **без кирилиці й українського перекладу в дужках** («Vidimo se! (Побачимось)» — заборонено, переклад — лише в `ukrainian_translation`). Тест — `supabase/tests/lexemes_examples.test.sql`.
- **Підказки письма й переказу** (з 2026-11-28): плитки «Підказки з уроку» — зі слів уроку. `scripts/hint_checks.py` (знімок слів уроків A0–A1 — `scripts/lesson_words_snapshot.json`, оновити — `--snapshot`) ділить підказки на «з уроку», «знайоме» (слова з попередніх уроків) і «нове»; «нове» або вправа без жодної підказки з уроку — помилка генератора `scripts/gen_writing.py` (SQL уже в main — попередження), неправильна форма, яку перевірка не впізнає, — у `HINTS_OK` партії з причиною. Звіт — `python3 -B scripts/gen_writing.py <партія> --hints`; самоперевірка — у CI.
- **Перевірка батчу слів:** будь-який генератор / батч лексем перед видачею проганяє `scripts/lexeme_checks.py` (`check_batch()` або `python3 -B scripts/lexeme_checks.py batch.json`): частина мови, рід, вид, `normalized`, переклад, приклади, дублікати. Помилки зупиняють батч, попередження — у звіт для носія.
  - **Генератори уроків** (A0 v4, A1 v3, A2 v2, A0 «Kućni ljubimci», дублі A0–A2; з 2026-11-19 — усі): новий модуль (SQL ще не в `main`) помилки зупиняють, і його SQL пише `register` / `regionality` / `usage_tags`. У A0 v4 / A1 v3 слово — кортеж `(lemma, normalized, ua, pos, vtype, forms, example[, {мітки}])`, без міток — `standard` / `general` / `[]` (`row_from_tuple()`). SQL, що вже в `main`, не змінюється (`merged_in_main()`): його помилки — лише попередження з позначкою «SQL уже в main» (`check_generated()`), виправлення — новим пакетом.
- `lemma` — це **слово або сталий вираз**, а не речення чи репліка діалогу. Корисні фрази й речення («Gdje je blagajna?») — у `phrases` (з `situation`), діалоги — у `conversations` / `conversation_turns` (з `level`, `situation`).
- Застарілий контент не видаляємо, а ставимо `status = 'DEPRECATED'`; застосунок показує лише `PUBLISHED`.
- Леми тільки латиницею (хорватська абетка). Кирилиця в лемі — помилка (так з'являлися `stвар`, `пожар -> požar`).
- **Перед видачею батчу прибери дублікати лем усередині нього**, бо інакше буде помилка `ON CONFLICT … cannot affect row a second time`.
- Умова `where` захищає леми іншого рівня й уже опубліковані леми від перезапису.
- Апострофи в тексті екрануй подвоєнням: `з''являтися`.
- Великі батчі генеруй скриптом у файл (`scripts/` або `content/`), а не текстом у чаті. Перевір скриптом унікальність, діакритики і відсутність заглушок.

# Регістр лексем (`lexemes.register`, рішення власника 2026-11-12)

Регістр — **як** уживають слово. Регіон (`regionality` — **де**) — окремий вимір: регіональне слово отримує регістр за тими самими визначеннями (*fjaka* — `colloquial` + `Dalmatia`; *bura*, *riva* — регіональні, але стандартні: `standard` + `Dalmatia`).

**Явні значення в усіх словах (рішення власника 2026-11-13):** до побудови B1 кожне слово (і `PUBLISHED`, і `DEPRECATED`) та кожне речення в `phrases` отримує всі три мітки — `register`, `regionality` (`general` або регіон), `usage_tags` (`{}`, якщо ознак немає). Порожнє поле — лише на час переходу і означає «ще не розмічено», а не «стандартне». Після розмітки поля стають **обов'язковими без значення за замовчуванням**: пакет, у якому слово без міток, не запуститься. Кожна позначка зберігає стару версію в `content_versions` і запис у `content_reviews`. Порядок — `docs/proposals/2026-11-12_b1_b2_dialogues_reading_situations.md` §4.3. Повна модель маркування (з `usage_tags`, `standard_lexeme_id`) — `LEARNING_SPEC.md` §18.

| `register` | Визначення | Приклади |
|---|---|---|
| `standard` | стандартне, нейтральне слово (порожньо — лише «ще не розмічено», до кінця переходу) | *hvala, kuća, Kako ste?* |
| `informal` | **літературне, але неофіційне** — друзі, родина, звертання на «ти» | *bok, ćao, Kako si?* (замість *Kako ste?*), *molim te, oprosti, vidimo se* |
| `colloquial` | **розмовне, нелітературне** (у словниках — «razg.»), зокрема регіональні діалектні слова | *kužiti, frka, kila, fjaka* |
| `slang` | **мова групи** — молодь, інтернет, професія | *frend, fora, kul* |

- `formal` — офіційне, книжне (*Poštovani, S poštovanjem*); `vulgar` — нецензурне (psovke): лише в модулі «18+» (рішення власника 2026-11-13), лише впізнавання, показується, коли користувач увімкнув контент 18+; образливі слова про групи людей (національність, релігійна належність, орієнтація, інвалідність) — включено, з тегом `offensive` (позначка «образа» на картці) і нейтральним відповідником у поясненні; бета (план діалогів §3а). Сленг (`slang` / `colloquial`) — окремі модулі B1 / B2 (§3б). Старі значення `regional`, `non_standard` (4 слова) нормалізує пакет розмітки (крок 2 плану, §4.3); з M24 у нових і змінених рядках їх не пропускає `CHECK`.
- **Схема (M24, `20261113100000_m24_lexeme_labels.sql`):** `CHECK` переліків `register`, `regionality`, `usage_tags` у `lexemes` і `phrases` (`lexemes_register_check` перевірено для всіх рядків у M25 — старих `regional` / `non_standard` у базі немає), `lexemes.standard_lexeme_id` — стандартний відповідник (не саме слово, `on delete set null`). З M25 (`20261113120000_m25_lexeme_labels_lock.sql`) мітки **обов'язкові** (`NOT NULL`, без default): пакет, у якому слово чи речення без трьох міток, не запуститься; адмінка (`/admin`, «Словник») питає регістр, регіон і ознаки.
- **Новий батч слів** (`scripts/lexeme_checks.py`, з 2026-11-13): мітка **без значення** (немає поля, `null`, `""`) або з **невідомим** значенням — **помилка**, не попередження; стандартне слово — явно `"register": "standard", "regionality": "general", "usage_tags": []`. Регіон з малої літери, регіон серед ознак, повтор ознаки, старі `regional` / `non_standard` — помилка. Необов'язкове `"standard_lemma"` — лема стандартного відповідника (не саме слово) → `standard_lexeme_id`.
- **Переклад — лише значення** (з 2026-11-13, `LEARNING_SPEC.md` §18): позначка, що дублює мітки, — «(регіонально: Далмація; сленг)», «(розм.)», «(загреб.)», «стандартно — X», «(сербська конструкція; хорватською — X)» — у новому батчі **помилка** (`translation_markers()` у `scripts/lexeme_checks.py`): регістр і регіон — у мітках, відповідник — `standard_lemma`, пояснення — `ukrainian_explanation`. Можна: позначку одного зі значень багатозначного слова (*pauk* «евакуатор (розм.); павук») і уточнення змісту («(Загреб)», «(істрійська паста)»). `standard_lemma` — лише опубліковане `standard` + `general` слово.
- **Стандартні відповідники наявних слів і чистка перекладів** (2026-11-13): `scripts/gen_lexeme_standard_links_20261113.py` → `supabase/data_fixes/20261113_lexeme_standard_links.sql` — 18 зв'язків (*pomidor* → *rajčica*, *kila* → *kilogram*, *tegla* → *staklenka*…), 13 перекладів без позначок, *kesa* `standard` → `colloquial`; вправи зі старим перекладом — той самий текст новим. Звіт — `content/reviews/2026-11-13_lexeme_standard_links.md` (відповідника ще немає: *onak* → *onako*, *gušt*, *spiza*…; сумнівні пари *advokat — odvjetnik*… — носію).
- Правила (словник слів, ознака «звертання на ти» у виразах, сумнівні слова) — `scripts/lexeme_register.py`; `check_register()` (викликає `scripts/lexeme_checks.py`): невідоме значення — помилка, слово з правил з іншим регістром — попередження. Нове розмовне чи сленгове слово — додати в правила з причиною.
- **Розмітка всіх наявних слів і речень** (2026-11-13): `scripts/gen_lexeme_labels_20261113.py` → `supabase/data_fixes/20261113_lexeme_labels.sql` — слова з правил і з ознаками (походження, наріччя, ідіоми, регіони) явно, решта — `standard` / `general` / `{}`; звіт — `content/reviews/2026-11-13_lexeme_labels.md`. Межа ознак походження: запозичення, яке учень чує як іншомовне чи розмовне (*vikend, šlag, šugaman, kusur*); давні засвоєні слова (*kuhinja, krumpir, šunka*) — без ознаки; непевне — носію.
- Перший пакет регістру (72 слова, 2026-11-12) — `scripts/gen_lexeme_register_20261112.py` за знімком робочої бази (запит — `python3 -B scripts/lexeme_register.py --query`, лише читання) → пакет `supabase/data_fixes/20261112_lexeme_register.sql` + звіт для носія `content/reviews/2026-11-12_lexeme_register.md`. Наявний `register` пакет не змінює; сумнівні слова (омоніми *pauk*, *kvadrat*) не позначає.
- Звертання на «ти» — і за займенником (*ti, te, tebi, si*), і за наказовим способом без займенника (*stani, drži se, piši mi, nemoj…*). Якщо у виразі є і «ти», і «ви» — не `informal`. Прислів'я з «ти» в загальному значенні (*Nikad ne reci nikad*) — порожньо.
- **Слова «лише впізнавати»** (2026-11-16, `LEARNING_SPEC.md` §18): у пакеті уроку слово з `lesson_items.target_skill = 'recognition'` (і будь-яке `vulgar`) — без `type_answer` і `speaking` до нього; впізнавання — `multiple_choice`, `fill_in_the_blank`, «прослухайте», картки. Перевіряє `supabase/tests/recognition_words.test.sql` (у CI і після «Apply SQL»); `target_skill` — лише `vocabulary`, `recognition`, `grammar`, `listening`, `speaking`, `writing`, `mediation`.

# Діалектні зразки й посилання на записи (рішення власника 2026-11-13)

- Діалект — **лише показати й впізнати**: текст про наріччя, зразки, 3–4 вправи на впізнавання за текстом (`multiple_choice`: «яке це наріччя», «стандартно — це…»). Вправ на слух, письма чи говоріння діалектом немає (`CURRICULUM.md` §32).
- Діалектний зразок — **без озвучення** (TTS вимовляє лише стандартну мову), біля нього — посилання на запис носія, якщо є (`DESIGN_SYSTEM.md` §4).
- **Посилання — лише на відкриті сторінки, де запис оприлюднив правовласник** (Звуковий атлас хорватських говорів, «Mići Princ» на CLARIN.SI / Hugging Face — CC BY-SA 4.0, CARNET Edutorij). Чужі аудіо **не копіюємо, не обрізаємо й не зберігаємо** в застосунку; біля посилання — назва джерела.
- Діалектний текст у зразку — короткий (речення), природний, з місцевістю; непевне — позначити для перевірки носієм (§81). Пісні й вірші — лише назва й посилання.
- Посилання зберігаються в даних уроку, не в коді; Claude готує список, **власник відкриває й перевіряє кожне** перед публікацією; раз на місяць — автоматична перевірка, що посилання відкриваються (задача при побудові B1).
