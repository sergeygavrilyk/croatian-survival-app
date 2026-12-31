-- =====================================================================
-- M42 · lexemes: рівень «знати твердо» (base_level), тип «word», рівень слова за уроком · 2026-12-31
-- Адитивна, ідемпотентна: дані не змінює. Далі — пакет data_fixes/20270106_1_lexeme_params.sql.
--
--   * base_level — рівень, на якому слово треба знати твердо (база); порожньо — слово «за темою».
--     Єдина ознака бази: vocabulary_type і frequency_rank про це не кажуть.
--   * vocabulary_type: нове значення word («звичайне слово»). Старе core дозволене, доки пакет даних його не замінить.
--   * ops.sync_lexeme_levels() — cefr слова = рівень уроку, де його вперше вчать: спершу уроки рівня (modules.track = core),
--     а якщо слова там немає — уроки поза рівнем. Лише опубліковане; слова без уроку не чіпає.
--     Викликати в кінці пакета, який додає в уроки наявні слова. Застосунок її не викликає.
-- Тест: supabase/tests/lexeme_params.test.sql → «ALL TESTS PASSED».
-- =====================================================================

alter table public.lexemes add column if not exists base_level text;

alter table public.lexemes drop constraint if exists lexemes_base_level_check;
alter table public.lexemes add constraint lexemes_base_level_check
  check (base_level is null or base_level in ('A0', 'A1', 'A2', 'B1', 'B2'));

comment on column public.lexemes.base_level is
  'Рівень, на якому слово треба знати твердо (база). NULL — слово за темою: лише впізнавати. Не те саме, що cefr — рівень першого уроку';
comment on column public.lexemes.vocabulary_type is
  'Що це за одиниця: word — звичайне слово, function_word — службове, formulaic — формула, collocation / chunk — вираз. Не ознака бази';

do $$
begin
  -- Повторний запуск після пакета даних не повертає старе значення core
  if not exists (select 1 from pg_constraint where conrelid = 'public.lexemes'::regclass and conname = 'lexemes_vocabulary_type_check'
                  and pg_get_constraintdef(oid) like '%''word''%') then
    alter table public.lexemes drop constraint if exists lexemes_vocabulary_type_check;
    alter table public.lexemes add constraint lexemes_vocabulary_type_check
      check (vocabulary_type in ('core', 'word', 'function_word', 'formulaic', 'collocation', 'chunk'));
  end if;
end $$;

-- ops створює й M20; тут — щоб міграція не залежала від порядку
create schema if not exists ops;

create or replace function ops.sync_lexeme_levels(p_reason text)
returns integer
language plpgsql
set search_path = ''
as $$
declare
  r record;
  n integer := 0;
begin
  if coalesce(btrim(p_reason), '') = '' then raise exception 'sync_lexeme_levels: потрібна причина'; end if;
  for r in
    select x.id, x.status, x.cefr, f.level_code, to_jsonb(x) as payload
      from public.lexemes x
      join (select i.item_id, coalesce(min(l.level_code) filter (where m.track = 'core'), min(l.level_code)) as level_code
              from public.lesson_items i
              join public.lessons l on l.id = i.lesson_id and l.status = 'PUBLISHED'
              join public.units u on u.id = l.unit_id
              join public.modules m on m.id = u.module_id
             where i.item_type = 'lexeme'
             group by i.item_id) f on f.item_id = x.id
     where x.status = 'PUBLISHED' and x.cefr is distinct from f.level_code
  loop
    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    values ('lexeme', r.id, coalesce((select max(v.version) from public.content_versions v where v.entity_type = 'lexeme' and v.entity_id = r.id), 0) + 1,
            r.payload, p_reason);
    update public.lexemes set cefr = r.level_code, version = coalesce(version, 1) + 1 where id = r.id;
    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('lexeme', r.id, r.status, r.status, 'auto_passed', 'script', '[]'::jsonb,
            p_reason || ': рівень ' || coalesce(r.cefr, '—') || ' → ' || r.level_code);
    n := n + 1;
  end loop;
  return n;
end $$;

revoke all on function ops.sync_lexeme_levels(text) from public, anon, authenticated;
