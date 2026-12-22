"""Тема граматики A0 «Теперішній час: radim, radiš, radi» в уроці 12 «Ким ви працюєте?» · 2026-12-22.

Запуск: python3 -B scripts/gen_a0_present_tense.py → supabase/data_fixes/20261222_a0_present_tense.sql
"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from full_lessons import uid

LESSON, LESSON_TITLE = '2fa5fa38-9641-5dc5-9156-6a3f7fe8035b', 'Урок 12: Ким ви працюєте?'
GID = uid('grammar_a0_present', 'A0', 'present')
TITLE = 'Теперішній час: radim, radiš, radi'
TITLE_HR = 'Prezent: radim, radiš, radi'
DESC = 'Як сказати «я працюю, ти працюєш»: закінчення -im і -am, питання й заперечення.'
RULES = [
    ('Raditi: radim, radiš, radi…',
     'У словнику дієслово стоїть у початковій формі: raditi — «працювати». Закінчення показує, хто це робить, тому ja, ti, mi часто не кажемо: Radim — «я працюю». Так само змінюються živjeti → živim, govoriti → govorim, učiti → učim. У «вони» закінчення -e: oni rade.',
     'radim, radiš, radi, radimo, radite, rade',
     [('Radim u uredu.', 'Я працюю в офісі.'), ('Gdje radiš?', 'Де ти працюєш?'), ('Ana radi kao kuharica.', 'Ана працює кухаркою.'),
      ('Živimo u Zagrebu.', 'Ми живемо в Загребі.'), ('Oni uče hrvatski.', 'Вони вчать хорватську.')]),
    ('Znati: znam, znaš, zna…',
     'Друга група має закінчення -am: znati → znam, pitati → pitam, trebati → trebam. Порівняйте: ja radim, але ja znam. У «вони» закінчення -aju: oni znaju. Є ще третя група (pisati → pišem) — про неї в A1.',
     'znam, znaš, zna, znamo, znate, znaju',
     [('Znam engleski.', 'Я знаю англійську.'), ('Znaš li ukrajinski?', 'Ти знаєш українську?'), ('Oni znaju tri jezika.', 'Вони знають три мови.'),
      ('Trebam posao.', 'Мені потрібна робота.')]),
    ('Питання й заперечення',
     'Щоб запитати «так чи ні», ставимо li одразу після дієслова: Radite li ovdje? Відповідаємо тим самим дієсловом: Radim. Щоб заперечити, додаємо ne перед дієсловом, окремим словом: Ne radim. Так працюють майже всі дієслова.',
     'Radite li…? · Radim. · Ne radim.',
     [('Radite li ovdje?', 'Ви тут працюєте?'), ('Radiš li? — Radim.', 'Ти працюєш? — Працюю.'), ('Ne radim u uredu.', 'Я не працюю в офісі.'),
      ('Ne znam.', 'Я не знаю.')]),
]
# (стара вправа того самого виду, питання, відповідь, варіанти)
SWAPS = [
    ('aae3e503-f726-539a-9be1-c4ee73c99b35', 'Яке слово пропущено? Ana ___ kao kuharica.', 'radi', ['radim', 'radi', 'radiš', 'rade']),
    ('16138d9f-ba6c-512a-ab17-ad17d107e12c', 'Як правильно: «Вони працюють в офісі.»?', 'Oni rade u uredu.',
     ['Oni radi u uredu.', 'Oni radimo u uredu.', 'Oni rade u uredu.', 'Oni radite u uredu.']),
]
REASON = 'a0_present_tense: стара версія'
NOTE = 'Бета: тема граматики A0 «Теперішній час» в уроці 12. Потрібна перевірка носієм.'
q = lambda s: "'" + s.replace("'", "''") + "'"
j = lambda v: q(json.dumps(v, ensure_ascii=False)) + '::jsonb'

for _, expl, _, ex in RULES:
    assert len(expl) >= 150 and len(ex) >= 4
for _, _, a, opts in SWAPS:
    assert a in opts and len(set(opts)) == 4

o = [f'''-- =====================================================================
-- Тема граматики A0 «{TITLE}» в уроці 12 «Ким ви працюєте?» · 2026-12-22
-- Згенеровано: python3 -B scripts/gen_a0_present_tense.py (не редагуйте вручну).
--   * 1 нова тема, {len(RULES)} правила; у уроці — між словами й вправами.
--   * {len(SWAPS)} вправи на теперішній час замість старих того самого виду; обов'язкових, як і було, 15.
--   * Нічого не видаляється: старі вправи — DEPRECATED, стара версія уроку — у content_versions.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: 20261222_a0_present_tense.sql — …».
-- =====================================================================

begin;
''',
f'''insert into public.grammar_topics (id, cefr, title_ua, title_hr, description, status)
values ({q(GID)}, 'A0', {q(TITLE)}, {q(TITLE_HR)}, {q(DESC)}, 'PUBLISHED')
on conflict (id) do nothing;
''']
for i, (t, e, p, ex) in enumerate(RULES, 1):
    o.append(f'''insert into public.grammar_rules (id, topic_id, title_ua, explanation_ua, pattern_hr, examples, order_index)
values ({q(uid('grammar_rule_a0_present', 'A0', 'present', i))}, {q(GID)}, {q(t)}, {q(e)}, {q(p)}, {j([dict(hr=h, ua=u) for h, u in ex])}, {i})
on conflict (id) do nothing;
''')
swaps = '\n'.join(f"  perform pg_temp.swap_mc({q(old)}, {q(uid('exercise_a0_present', 'A0', old))}, {q(qu)}, {q(a)}, {j(op)});" for old, qu, a, op in SWAPS)
o.append(f'''-- вправа — нова на місці старої (вибір відповіді); стара — DEPRECATED
create or replace function pg_temp.swap_mc(p_old uuid, p_new uuid, p_question text, p_answer text, p_options jsonb) returns void language plpgsql as $f$
declare v_n int;
begin
  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status)
  select p_new, 'multiple_choice', p_question, p_answer, p_options, e.level, e.order_index, 'PUBLISHED'
    from public.exercises e where e.id = p_old and e.exercise_type = 'multiple_choice';
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Немає вправи % — звірте базу', p_old; end if;
  update public.lesson_items set item_id = p_new, target_skill = 'grammar'
   where lesson_id = '{LESSON}' and item_type = 'exercise' and item_id = p_old;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'Вправи % немає в уроці — звірте базу', p_old; end if;
  update public.exercises set status = 'DEPRECATED' where id = p_old
     and not exists (select 1 from public.lesson_items x where x.item_type = 'exercise' and x.item_id = p_old);
end $f$;

do $$
declare
  v_lesson constant uuid := '{LESSON}';
  v_topic constant uuid := '{GID}';
  v_pos int;
begin
  if exists (select 1 from public.lesson_items where lesson_id = v_lesson and item_type = 'grammar' and item_id = v_topic) then return; end if;  -- уже зроблено
  if not exists (select 1 from public.lessons where id = v_lesson and title_ua = {q(LESSON_TITLE)} and status = 'PUBLISHED') then
    raise exception 'Немає уроку «{LESSON_TITLE}» — звірте базу';
  end if;
  if exists (select 1 from public.lesson_items where lesson_id = v_lesson and item_type = 'grammar') then
    raise exception 'В уроці 12 вже є інша тема граматики — звірте базу';
  end if;
  insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
  select 'lesson', l.id, coalesce((select max(version) from public.content_versions where entity_type = 'lesson' and entity_id = l.id), 0) + 1,
         jsonb_build_object('lesson', to_jsonb(l), 'items', (select jsonb_agg(to_jsonb(li) order by li.order_index) from public.lesson_items li where li.lesson_id = l.id)),
         {q(REASON)}
    from public.lessons l where l.id = v_lesson;
  -- тема — перед першою вправою
  select min(order_index) into v_pos from public.lesson_items where lesson_id = v_lesson and item_type = 'exercise';
  -- зсув у два кроки: місце в уроці унікальне
  update public.lesson_items set order_index = order_index + 1000 where lesson_id = v_lesson and order_index >= v_pos;
  update public.lesson_items set order_index = order_index - 999 where lesson_id = v_lesson and order_index >= 1000;
  insert into public.lesson_items (lesson_id, item_type, item_id, order_index, target_skill) values (v_lesson, 'grammar', v_topic, v_pos, 'grammar');
  insert into public.lesson_grammar (lesson_id, grammar_topic_id) values (v_lesson, v_topic) on conflict do nothing;
{swaps}
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  values ('grammar_topic', v_topic, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)}),
         ('lesson', v_lesson, 'PUBLISHED', 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, {q(NOTE)});
end $$;

-- Самоперевірка
do $$
declare v_rules int; v_ex int; v_types int; v_gram int;
begin
  select count(*) into v_rules from public.grammar_rules where topic_id = '{GID}';
  select count(*), count(distinct e.exercise_type) into v_ex, v_types from public.lesson_items li join public.exercises e on e.id = li.item_id and e.status = 'PUBLISHED'
   where li.lesson_id = '{LESSON}' and li.item_type = 'exercise' and li.required;
  select count(*) into v_gram from public.lesson_items where lesson_id = '{LESSON}' and item_type = 'grammar';
  if v_rules <> {len(RULES)} or v_ex <> 15 or v_types <> 6 or v_gram <> 1 then
    raise exception 'Помилка: правил %, вправ %, видів %, тем %', v_rules, v_ex, v_types, v_gram;
  end if;
  raise notice 'Готово: 20261222_a0_present_tense.sql — тема «{TITLE}», правил: %, вправ в уроці 12: %', v_rules, v_ex;
end $$;

commit;
''')
out = Path(__file__).parent.parent / 'supabase/data_fixes/20261222_a0_present_tense.sql'
out.write_text('\n'.join(o), encoding='utf-8')
print(out, GID)
