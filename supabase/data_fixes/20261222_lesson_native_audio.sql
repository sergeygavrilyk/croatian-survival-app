-- =====================================================================
-- «Послухати носія»: посилання на записи в уроках A1 «Урок 89: Краї Хорватії» і A2 «Урок 69: Загреб і Загор’є» · 2026-12-22
--   * Лише посилання на сторінки Звукового атласу хорватських говорів; звук не копіюємо.
--   * Стара версія уроку — у content_versions, запис — у content_reviews. Прогрес користувачів не змінюється.
--   * Безпечно запускати повторно (зроблене пропускається). Потрібна міграція M35.
-- Запуск: workflow «Apply SQL (production)». Очікуване повідомлення: «Готово: … уроків: 2».
-- Тест: supabase/tests/lesson_external_links.test.sql.
-- =====================================================================
do $native$
declare
  c_tag constant text := 'lesson_native_audio 2026-12-22';
  c_source constant text := 'Звуковий атлас хорватських говорів';
  c_license constant text := 'Усі права захищено (Zvučni atlas hrvatskih govora) — лише посилання';
  c_data constant jsonb := '[
    {"level": "A1", "title": "Урок 89: Краї Хорватії", "links": [
      {"title_ua": "Кайкавська", "place": "Krapina, Загор’є", "hr": "Jesi li danas kupila mlijeko?", "ua": "Ти сьогодні купила молоко?",
       "url": "https://hrvatski-zvucni-atlas.com/interaktivni-zemljovid.html?r=216&m=31"},
      {"title_ua": "Чакавська", "place": "Postira, Далмація", "hr": "Jesi li danas kupila mlijeko?", "ua": "Ти сьогодні купила молоко?",
       "url": "https://hrvatski-zvucni-atlas.com/interaktivni-zemljovid.html?r=216&m=52"}
    ]},
    {"level": "A2", "title": "Урок 69: Загреб і Загор’є", "links": [
      {"title_ua": "Кайкавська", "place": "Krapina, Загор’є", "hr": "Moj djed je uvijek govorio tako.", "ua": "Мій дідусь завжди так говорив.",
       "url": "https://hrvatski-zvucni-atlas.com/interaktivni-zemljovid.html?r=220&m=31"}
    ]}
  ]'::jsonb;
  w record;
  x public.lessons%rowtype;
  v_links jsonb;
  v_changed int := 0;
begin
  for w in select * from jsonb_to_recordset(c_data) as d(level text, title text, links jsonb) loop
    if (select count(*) from public.lessons where level_code = w.level and title_ua = w.title and status = 'PUBLISHED') <> 1 then
      raise exception 'Очікували рівно один опублікований урок % «%»', w.level, w.title;
    end if;
    select * into x from public.lessons where level_code = w.level and title_ua = w.title and status = 'PUBLISHED';
    select jsonb_agg(e.link || jsonb_build_object('source', c_source, 'license', c_license) order by e.n) into v_links
      from jsonb_array_elements(w.links) with ordinality as e(link, n);
    continue when x.external_links = v_links;
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lesson', x.id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lesson' and v.entity_id = x.id), 0) + 1,
            to_jsonb(x), c_tag || ': додано посилання на записи носіїв');
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lesson', x.id, x.status, x.status, 'approved', 'human', '[]'::jsonb, c_tag || ': додано посилання на записи носіїв');
    update public.lessons set external_links = v_links, updated_at = now() where id = x.id;
    v_changed := v_changed + 1;
  end loop;

  if (select count(*) from jsonb_to_recordset(c_data) as d(level text, title text, links jsonb)
        join public.lessons l on l.level_code = d.level and l.title_ua = d.title and l.status = 'PUBLISHED'
       where jsonb_array_length(l.external_links) = jsonb_array_length(d.links)) <> 2 then
    raise exception 'Посилання записано не в обидва уроки';
  end if;
  raise notice 'Готово: 20261222_lesson_native_audio.sql — уроків: %', v_changed;
end $native$;
