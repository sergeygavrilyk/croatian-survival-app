-- =====================================================================
-- Форми слів і дублі в словнику · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_lexeme_forms_cleanup_20261222.py (не редагуйте вручну).
--   1. DEPRECATED (приховати, НЕ видалити) — 23: форми слів, які вже є в словнику (restoranu, volim…), і дублі.
--      Слово вже стоїть в уроці, вправі чи повтореннях користувача — файл зупиниться, у базі нічого не зміниться.
--   2. Виправити лему — 7: neke → neki, daleki → dalek, formalni → formalan, diplomata → diplomat, taoc → talac,
--      spisi → spis, java → na javi. id той самий.
--   3. sam — переклад «сам; один» (було «поодинці»).
--   Стара версія — у content_versions, запис — у content_reviews. Повторний запуск нічого не змінює.
-- Тест: supabase/tests/lexeme_forms_cleanup.test.sql.
-- Очікуване повідомлення: «Готово: приховано 23, виправлено 8».
-- =====================================================================

begin;

do $fix$
declare
  w record;
  x public.lexemes%rowtype;
  v_dep int := 0;
  v_fix int := 0;
  v_busy text;
  c_dep constant jsonb := '[{"id": "5b539118-07e8-4366-a0ec-72960fed3e93", "old": "restoranu", "std": "restoran"}, {"id": "be08a26d-4121-4f8a-9118-299a53ee2e77", "old": "stvari", "std": "stvar"}, {"id": "3b7f5e2a-a10e-4891-b4ce-7eefd94a622b", "old": "novom", "std": "nov"}, {"id": "0f3ea456-7d3a-422e-9fd0-1607b3aac167", "old": "prometna", "std": "prometan"}, {"id": "64578fd2-55c7-4da0-a0bc-6ab96fb41f3b", "old": "onom", "std": "onaj"}, {"id": "a45f9092-d4e8-4a43-9d1f-4fc05747ad80", "old": "ga", "std": "on"}, {"id": "92efb512-020c-4bb3-aac7-c3056e1889af", "old": "hoćemo", "std": "htjeti"}, {"id": "33dcb354-a4f5-4fd3-95af-63c6ccf34c9b", "old": "je", "std": "biti"}, {"id": "ea924157-e547-4630-ada5-8741875858ef", "old": "jesi", "std": "biti"}, {"id": "4ced4374-3395-48e4-ac10-66686514d822", "old": "moram", "std": "morati"}, {"id": "6384231e-8e8c-426a-a660-aff78ba945d2", "old": "trebam", "std": "trebati"}, {"id": "8563e795-db26-47b1-b7a4-321b5ef7e2be", "old": "vidimo", "std": "vidjeti"}, {"id": "a643e120-8296-4044-9386-d36a00f6afa3", "old": "vidio", "std": "vidjeti"}, {"id": "e893e434-c240-40e5-a0d8-1c93ab109291", "old": "volim", "std": "voljeti"}, {"id": "0ef33549-561b-4b7b-a62a-d379b2d52684", "old": "želim", "std": "željeti"}, {"id": "ecba931d-b5b9-44c0-b418-eefd9d100091", "old": "želiš", "std": "željeti"}, {"id": "1eb2af15-31cd-4a9b-8894-cdd25f8577cf", "old": "znam", "std": "znati"}, {"id": "ff18c363-ef2f-4623-b7f2-6f979350ea34", "old": "znaš", "std": "znati"}, {"id": "7d6b0779-d985-4e4b-a525-735c18ea9131", "old": "glatak", "std": "gladak"}, {"id": "97a6b4aa-897a-4d56-bed3-380497602600", "old": "suvremeni", "std": "suvremen"}, {"id": "05442b02-edef-4076-884c-807cd6373320", "old": "prava", "std": "pravo"}, {"id": "4975e5f4-f960-4a11-a294-1b927d49203a", "old": "budilika", "std": "budilica"}, {"id": "e49b0db4-9c5a-4f79-9db7-8b79b95d09f9", "old": "glasanje", "std": "glasovanje"}]'::jsonb;
  c_fix constant jsonb := '[{"id": "128bcf70-135e-49f3-9bd2-86c33eeb5edc", "old": "neke", "lemma": "neki", "norm": "neki", "pos": "pronoun", "vt": "core", "tr": "якийсь; деякий", "forms": {"f": "neka", "n": "neko"}, "expl": "Змінюється за родом і числом: neki čovjek, neka žena, neko mjesto; neke trgovine — «деякі магазини».", "ex": ["Zvao te neki čovjek.", "Neke trgovine rade nedjeljom."]}, {"id": "75205b4f-4835-4ea0-b033-77f803770813", "old": "daleki", "lemma": "dalek", "norm": "dalek", "pos": "adjective", "vt": "core", "tr": "далекий", "forms": {"f": "daleka", "n": "daleko"}, "expl": null, "ex": ["To je bilo u dalekoj prošlosti."]}, {"id": "7acad162-56e0-4a02-8d5a-4af06f113333", "old": "formalni", "lemma": "formalan", "norm": "formalan", "pos": "adjective", "vt": "core", "tr": "формальний", "forms": {"f": "formalna", "n": "formalno"}, "expl": null, "ex": ["Za razgovor za posao trebam formalnu odjeću."]}, {"id": "fc396990-998e-48dd-916c-0f603daaa638", "old": "diplomata", "lemma": "diplomat", "norm": "diplomat", "pos": "noun", "vt": "core", "tr": "дипломат", "forms": {"gender": "m", "gen": "diplomata"}, "expl": "Хорватською — diplomat. Diplomata в називному відмінку — сербська форма.", "ex": ["Njezin otac je diplomat."]}, {"id": "8ddd8b35-92cb-43b5-9f59-fc6fbc672922", "old": "taoc", "lemma": "talac", "norm": "talac", "pos": "noun", "vt": "core", "tr": "заручник", "forms": {"gender": "m", "gen": "taoca", "plural": "taoci"}, "expl": "Чергування l / o: talac, але taoca, taoci.", "ex": ["Svi taoci su oslobođeni."]}, {"id": "09cd7d6b-4531-47e9-a5b6-9da12c9fe680", "old": "spisi", "lemma": "spis", "norm": "spis", "pos": "noun", "vt": "core", "tr": "документ; справа (судова, службова)", "forms": {"gender": "m", "plural": "spisi"}, "expl": null, "ex": ["Svi spisi su u arhivi suda."]}, {"id": "a411abb1-2f9c-4cd2-b920-6505ec542584", "old": "java", "lemma": "na javi", "norm": "na javi", "pos": "phrase", "vt": "chunk", "tr": "наяву; насправді", "forms": {}, "expl": "Сталий вираз. Протилежне — u snu («уві сні»).", "ex": ["To se dogodilo na javi, a ne u snu."]}, {"id": "2f1c60e6-44f9-43b5-a045-ab3fc18491e1", "old": "sam", "lemma": "sam", "norm": "sam", "pos": "pronoun", "vt": "core", "tr": "сам; один", "forms": {"f": "sama", "n": "samo"}, "expl": "Змінюється за родом: sam, sama, samo. Так само пишеться форма дієслова biti: ja sam — «я є».", "ex": ["Večeras sam sam kod kuće."]}]'::jsonb;
begin
  -- 0. Слова, які ховаємо, ніде не використано
  select string_agg(l.lemma, ', ') into v_busy
    from jsonb_to_recordset(c_dep) as d(id uuid, old text) join public.lexemes l on l.id = d.id and l.status = 'PUBLISHED'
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
    select * into x from public.lexemes where id = w.id;
    if x.id is null then raise exception 'Немає слова % (%)', w.old, w.id; end if;
    continue when x.status = 'DEPRECATED';
    if x.lemma <> w.old then raise exception 'Під id % — «%», а не «%»', w.id, x.lemma, w.old; end if;
    if not exists (select 1 from public.lexemes where lower(lemma) = w.std and status = 'PUBLISHED') then
      raise exception 'Немає опублікованого слова % (для %)', w.std, w.old;
    end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', x.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = x.id), 0) + 1,
            to_jsonb(x), 'lexeme_forms_cleanup 2026-12-22: форма слова або дубль — у словнику вже є ' || w.std);
    update public.lexemes set status = 'DEPRECATED', version = coalesce(version, 1) + 1, updated_at = now() where id = x.id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', x.id, x.status, 'DEPRECATED', 'approved', 'human', '[]'::jsonb,
            'lexeme_forms_cleanup 2026-12-22: форма слова або дубль — у словнику вже є ' || w.std);
    v_dep := v_dep + 1;
  end loop;

  -- 2–3. Лема, переклад, форми
  for w in select * from jsonb_to_recordset(c_fix)
             as f(id uuid, old text, lemma text, norm text, pos text, vt text, tr text, forms jsonb, expl text, ex jsonb) loop
    select * into x from public.lexemes where id = w.id;
    if x.id is null then raise exception 'Немає слова % (%)', w.old, w.id; end if;
    continue when x.lemma = w.lemma and x.ukrainian_translation = w.tr;
    if x.lemma <> w.old then raise exception 'Під id % — «%», а не «%»', w.id, x.lemma, w.old; end if;
    if exists (select 1 from public.lexemes where lower(lemma) = w.lemma and id <> w.id) then
      raise exception 'Лема % уже є в словнику — % не перейменовую', w.lemma, w.old;
    end if;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', x.id, coalesce((select max(version) from public.content_versions where entity_type = 'lexeme' and entity_id = x.id), 0) + 1,
            to_jsonb(x), 'lexeme_forms_cleanup 2026-12-22: виправлено лему або переклад');
    update public.lexemes
       set lemma = w.lemma, normalized = w.norm, part_of_speech = w.pos, vocabulary_type = w.vt, ukrainian_translation = w.tr,
           forms = w.forms, ukrainian_explanation = w.expl, examples = w.ex, version = coalesce(version, 1) + 1, updated_at = now()
     where id = x.id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', x.id, x.status, x.status, 'approved', 'human', '[]'::jsonb,
            'lexeme_forms_cleanup 2026-12-22: було «' || x.lemma || ' — ' || x.ukrainian_translation || '»');
    v_fix := v_fix + 1;
  end loop;

  -- Самоперевірка
  if exists (select 1 from jsonb_to_recordset(c_dep) as d(id uuid) join public.lexemes l on l.id = d.id where l.status <> 'DEPRECATED') then
    raise exception 'Не всі форми й дублі приховано';
  end if;
  if (select count(*) from jsonb_to_recordset(c_fix) as f(id uuid, lemma text) join public.lexemes l on l.id = f.id and l.lemma = f.lemma) <> 8 then
    raise exception 'Не всі леми виправлено';
  end if;
  raise notice 'Готово: приховано %, виправлено %', v_dep, v_fix;
end $fix$;

commit;
