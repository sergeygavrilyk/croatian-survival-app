-- =====================================================================
-- Словник: 7 слів з помилкою в лемі чи перекладі + повтор прикладу koliko / sat · 2026-12-22
--   1. DEPRECATED (приховати, НЕ видалити): pijesok (є pijesak), naprimjer (є na primjer).
--   2. Виправити лему (id той самий): povrtnjar → povrtnjak, invalidskim kolicima → invalidska kolica,
--      stalak za kišobrani → stalak za kišobrane.
--   3. Виправити переклад: suhozid — «суха кладка», ribarska mreža — «рибальська сітка».
--   4. koliko: другий приклад «Koliko je sati?» збігався з прикладом слова sat — новий приклад.
--   Запускається після 20261222_lexeme_examples_sentences.sql (порядок — за назвою).
--   Слова шукаємо за лемою (id у коментарях даних — з робочої бази). Якщо слово, яке ховаємо, стоїть в уроці, вправі чи повтореннях, файл зупиниться й нічого не змінить.
--   Стара версія — у content_versions, запис — у content_reviews. Повторний запуск нічого не змінює.
-- Тест: supabase/tests/lexeme_word_fixes.test.sql.
-- Очікуване повідомлення: «Готово: 20261222_lexeme_word_fixes.sql — приховано: 2, виправлено: 6».
-- =====================================================================

do $$
declare
  c_tag constant text := 'lexeme_word_fixes 2026-12-22';
  c_dep constant jsonb := '[
    {"id": "e8f562a7-5f52-4bbf-bc45-58a9c3012964", "old": "pijesok", "std": "pijesak"},
    {"id": "4a79772c-7f6c-4f5b-b0d6-7267d4b791fb", "old": "naprimjer", "std": "na primjer"}
  ]'::jsonb;
  c_fix constant jsonb := '[
    {"id": "e6da6d51-4ccf-4bff-9200-d9060b3e4211", "old": "povrtnjar", "lemma": "povrtnjak", "norm": "povrtnjak", "tr": "город",
     "ex": ["Baka ima povrtnjak iza kuće."], "why": "лема: povrtnjar — той, хто вирощує овочі; город — povrtnjak"},
    {"id": "af9c5603-ce19-4513-a2e1-336e9977f93a", "old": "invalidskim kolicima", "lemma": "invalidska kolica", "norm": "invalidska kolica", "tr": "інвалідний візок",
     "ex": ["Djed se kreće u invalidskim kolicima."], "why": "лема була у відмінковій формі"},
    {"id": "669dbf0c-92d8-49e3-a3f7-886a5e11d090", "old": "stalak za kišobrani", "lemma": "stalak za kišobrane", "norm": "stalak za kisobrane", "tr": "підставка для парасоль",
     "ex": null, "why": "лема: неправильний відмінок (za kišobrane)"},
    {"id": "2b9f9b90-a95e-4d5f-86af-bf09ee5d4bef", "old": "suhozid", "lemma": "suhozid", "norm": "suhozid", "tr": "суха кладка (кам''яна стіна без розчину)",
     "ex": null, "why": "переклад: не «сухостій», а суха кладка"},
    {"id": "899f6bd1-4a39-4f2a-bad4-81262379e862", "old": "ribarska mreža", "lemma": "ribarska mreža", "norm": "ribarska mreza", "tr": "рибальська сітка",
     "ex": null, "why": "переклад: сітка, а не мережа"},
    {"id": "0c787ad3-97ed-412a-a9c7-f872c14353eb", "old": "koliko", "lemma": "koliko", "norm": "koliko", "tr": null,
     "ex": ["Koliko to košta?", "Koliko imate djece?"], "why": "приклад «Koliko je sati?» уже є в слова sat"}
  ]'::jsonb;
  w record;
  x public.lexemes%rowtype;
  v_dep int := 0;
  v_fix int := 0;
  v_busy text;
begin
  -- 0. Слова, які ховаємо, ніде не використано
  select string_agg(l.lemma, ', ') into v_busy
    from jsonb_to_recordset(c_dep) as d(old text) join public.lexemes l on l.lemma = d.old and l.status = 'PUBLISHED'
   where exists (select 1 from public.lesson_items i where i.item_type = 'lexeme' and i.item_id = l.id)
      or exists (select 1 from public.exercises e where e.lexeme_id = l.id and e.status = 'PUBLISHED')
      or exists (select 1 from public.user_progress p where p.lexeme_id = l.id)
      or exists (select 1 from public.srs_reviews r where r.lexeme_id = l.id)
      or exists (select 1 from public.lexemes s where s.standard_lexeme_id = l.id);
  if v_busy is not null then
    raise exception 'Слово стоїть в уроці, вправі, повтореннях або є чиїмось відповідником: %', v_busy;
  end if;

  -- 1. DEPRECATED
  for w in select * from jsonb_to_recordset(c_dep) as d(id uuid, old text, std text) loop
    x := null;
    select * into x from public.lexemes where lemma = w.old;
    if x.id is null then raise exception 'Немає слова % (%)', w.old, w.id; end if;
    continue when x.status = 'DEPRECATED';
    if not exists (select 1 from public.lexemes where lemma = w.std and status = 'PUBLISHED') then
      raise exception 'Немає опублікованого слова % (для %)', w.std, w.old;
    end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', x.id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = x.id), 0) + 1,
            to_jsonb(x), c_tag || ': дубль з помилкою — у словнику є ' || w.std);
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', x.id, x.status, 'DEPRECATED', 'approved', 'human', '[]'::jsonb, c_tag || ': дубль з помилкою — у словнику є ' || w.std);
    update public.lexemes set status = 'DEPRECATED', version = coalesce(version, 1) + 1, updated_at = now() where id = x.id;
    v_dep := v_dep + 1;
  end loop;

  -- 2–4. Лема, переклад, приклади
  for w in select * from jsonb_to_recordset(c_fix) as f(id uuid, old text, lemma text, norm text, tr text, ex jsonb, why text) loop
    x := null;
    select * into x from public.lexemes where lemma in (w.old, w.lemma) and status = 'PUBLISHED';
    if x.id is null then raise exception 'Немає слова % (%)', w.old, w.id; end if;
    continue when x.lemma = w.lemma and x.ukrainian_translation = coalesce(w.tr, x.ukrainian_translation)
                  and x.examples = coalesce(w.ex, x.examples);
    if exists (select 1 from public.lexemes where lower(lemma) = lower(w.lemma) and id <> x.id) then
      raise exception 'Лема % уже є в словнику', w.lemma;
    end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', x.id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = x.id), 0) + 1,
            to_jsonb(x), c_tag || ': ' || w.why);
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', x.id, x.status, x.status, 'approved', 'human', '[]'::jsonb, c_tag || ': ' || w.why);
    update public.lexemes
       set lemma = w.lemma, normalized = w.norm,
           ukrainian_translation = coalesce(w.tr, ukrainian_translation),
           examples = coalesce(w.ex, examples),
           version = coalesce(version, 1) + 1, updated_at = now()
     where id = x.id;
    v_fix := v_fix + 1;
  end loop;

  -- Самоперевірка
  if exists (select 1 from jsonb_to_recordset(c_dep) as d(old text) join public.lexemes l on l.lemma = d.old where l.status <> 'DEPRECATED') then
    raise exception 'Не всі дублі приховано';
  end if;
  if (select count(*) from jsonb_to_recordset(c_fix) as f(lemma text, tr text, ex jsonb) join public.lexemes l on l.lemma = f.lemma and l.status = 'PUBLISHED'
        and l.ukrainian_translation = coalesce(f.tr, l.ukrainian_translation) and l.examples = coalesce(f.ex, l.examples)) <> 6 then
    raise exception 'Не всі леми виправлено';
  end if;
  raise notice 'Готово: 20261222_lexeme_word_fixes.sql — приховано: %, виправлено: %', v_dep, v_fix;
end $$;
