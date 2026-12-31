#!/usr/bin/env python3
"""«Змініть форму слова» і позначки тем → SQL. Дані — scripts/change_form_data.py; вправи перевіряє код застосунку.
  python3 -B scripts/gen_change_form.py [--check]  →  supabase/data_fixes/20270113_1_change_form_trial.sql"""
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'scripts'))
from change_form_data import TOPICS  # noqa: E402
from full_lessons import uid  # noqa: E402
from lexeme_checks import merged_in_main  # noqa: E402

NAME = '20270113_1_change_form_trial.sql'
OUT = ROOT / 'supabase' / 'data_fixes' / NAME

new, tags = [], []
for t in TOPICS:
    for i, (question, base, answer, ua, rule, *accept) in enumerate(t['new'], 1):
        task = {'base': base, 'ua': ua, 'rule_ua': rule, **({'accept': accept} if accept else {})}
        new.append({'id': uid('change_form', t['id'], question), 'topic': t['id'], 'level': t['cefr'], 'q': question, 'a': answer, 'n': i, 'task': task})
    tags += [{'id': i, 'topic': t['id'], 'a': a} for i, a in t['tag']]
assert len({r['id'] for r in new}) == len(new) and len({r['id'] for r in tags}) == len(tags), 'повтор вправи'

rows = [{'where': r['q'], 'exercise_type': 'change_form', 'question_text': r['q'], 'correct_answer': r['a'], 'task': r['task']} for r in new]
check = subprocess.run(['node', '--experimental-strip-types', '--no-warnings', str(ROOT / 'scripts/dev/check_exercises.mts')],
                       input=json.dumps(rows, ensure_ascii=False), capture_output=True, text=True, encoding='utf-8')
if check.returncode or json.loads(check.stdout):
    sys.exit(check.stderr or '\n'.join(json.loads(check.stdout)))

js = lambda items: ('[' + ',\n'.join(json.dumps(r, ensure_ascii=False) for r in items) + ']').replace("'", "''")
SQL = f"""-- =====================================================================
-- «Змініть форму слова»: проба на {len(TOPICS)} темах граматики
-- Згенеровано: python3 -B scripts/gen_change_form.py (не редагуйте вручну). Після міграції M44.
--   * {len(new)} нових вправ change_form ({', '.join(t['title'] for t in TOPICS)}); в уроки не додаються — лише «Потренувати тему».
--   * {len(tags)} наявних «Вставте слово» отримують тему (grammar_topic_id). Поле нове й порожнє, тож старої версії немає; тексти не змінюються.
--   * Повторний запуск нічого не змінює.
-- Очікуване повідомлення: «Готово: {NAME} — нових вправ: {len(new)}, позначених: {len(tags)}» (у копії бази з нуля позначених може бути менше).
-- =====================================================================

do $$
declare
  v_new constant jsonb := '{js(new)}';
  v_tags constant jsonb := '{js(tags)}';
  v_n integer;
  v_t integer;
begin
  select count(*) into v_n from public.grammar_topics where status = 'PUBLISHED' and id in (select (x ->> 'topic')::uuid from jsonb_array_elements(v_new) x);
  if v_n <> {len(TOPICS)} then raise exception 'Тем граматики: % замість {len(TOPICS)} — звірте базу', v_n; end if;
  if exists (select 1 from jsonb_to_recordset(v_tags) d(id uuid, a text) join public.exercises e on e.id = d.id
              where e.correct_answer <> d.a or e.exercise_type <> 'fill_in_the_blank') then
    raise exception 'Вправа для позначки — не та, що очікували: звірте базу';
  end if;

  insert into public.exercises (id, exercise_type, question_text, correct_answer, options, level, order_index, status, task, grammar_topic_id)
  select d.id, 'change_form', d.q, d.a, null, d.level, d.n, 'PUBLISHED', d.task, d.topic
    from jsonb_to_recordset(v_new) d(id uuid, topic uuid, level text, q text, a text, n integer, task jsonb)
  on conflict (id) do nothing;
  insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
  select 'exercise', d.id, null, 'PUBLISHED', 'auto_passed', 'ai', '[]'::jsonb, 'change_form_trial: «Змініть форму слова». Бета, потрібна перевірка носієм.'
    from jsonb_to_recordset(v_new) d(id uuid)
   where not exists (select 1 from public.content_reviews c where c.entity_type = 'exercise' and c.entity_id = d.id and c.notes like 'change_form_trial:%');

  update public.exercises e set grammar_topic_id = d.topic
    from jsonb_to_recordset(v_tags) d(id uuid, topic uuid)
   where e.id = d.id and e.grammar_topic_id is null;

  select count(*) filter (where exercise_type = 'change_form'), count(*) filter (where exercise_type = 'fill_in_the_blank') into v_n, v_t
    from public.exercises where grammar_topic_id is not null and status = 'PUBLISHED'
     and id in (select (x ->> 'id')::uuid from jsonb_array_elements(v_new || v_tags) x);
  if v_n <> {len(new)} then raise exception 'Нових вправ: % замість {len(new)}', v_n; end if;
  raise notice 'Готово: {NAME} — нових вправ: %, позначених: %', v_n, v_t;
end $$;
"""
print(f'Нових вправ {len(new)}, позначених {len(tags)}')
if '--check' not in sys.argv:
    if merged_in_main(OUT):
        sys.exit('Файл уже в main — зміни новим пакетом')
    OUT.write_text(SQL, encoding='utf-8')
