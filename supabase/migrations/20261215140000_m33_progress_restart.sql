-- =====================================================================
-- M33 · «Почати з початку» · 2026-12-15
--   * public.progress_restarts — копія прогресу, який людина прибрала, щоб почати заново. Зберігається 30 днів.
--   * public.restart_progress(p_user, p_scope) — 'ALL' (увесь курс) або рівень ('A1'): в одній транзакції копіює і прибирає
--     уроки, слова в повтореннях, тексти й перевірки; для 'ALL' — ще помилки й навички. Рівень профілю → початок.
--   * public.undo_progress_restart(p_user) — повертає останню копію. Вивчене після перезапуску не губиться: якщо запис є
--     і там, і там, лишається сильніший.
--   * public.progress_restart_info(p_user) — чи є що повернути; заодно видаляє копії, старші за 30 днів (усіх користувачів).
--   Історія занять (analytics_events, srs_reviews, спроби письма й говоріння) і серія днів не змінюються.
--   Запускає лише сервер застосунку службовим ключем (як записи M31); p_user — з сесії. anon / authenticated — ні.
--   Наявні дані міграція не змінює. Повторний запуск безпечний.
-- Запуск: workflow «Apply SQL (production)» після мержу й Approve власника.
-- Тест: supabase/tests/progress_restart.test.sql → «ALL TESTS PASSED».
-- =====================================================================

create table if not exists public.progress_restarts (
  id             uuid primary key default gen_random_uuid(),
  user_id        uuid not null references auth.users (id) on delete cascade,
  scope          text not null check (scope ~ '^(ALL|[ABC][0-9])$'),
  previous_level text,
  lessons_count  integer not null default 0,
  words_count    integer not null default 0,
  snapshot       jsonb not null default '{}'::jsonb,
  created_at     timestamptz not null default now(),
  expires_at     timestamptz not null default now() + interval '30 days',
  restored_at    timestamptz
);

comment on table public.progress_restarts is '«Почати з початку»: копія прибраного прогресу на 30 днів. Пише лише restart_progress() / undo_progress_restart().';

create index if not exists progress_restarts_user_idx on public.progress_restarts (user_id, created_at desc);
create index if not exists progress_restarts_expires_idx on public.progress_restarts (expires_at);

alter table public.progress_restarts enable row level security;

drop policy if exists "progress_restarts: own rows" on public.progress_restarts;
create policy "progress_restarts: own rows" on public.progress_restarts
  for select to authenticated using ((select auth.uid()) = user_id);

revoke all on public.progress_restarts from anon, authenticated;
grant select (id, user_id, scope, previous_level, lessons_count, words_count, created_at, expires_at, restored_at)
  on public.progress_restarts to authenticated;
grant select, insert, update, delete on public.progress_restarts to service_role;

-- ---------------------------------------------------------------- почати заново
create or replace function public.restart_progress(p_user uuid, p_scope text)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_all     boolean := p_scope = 'ALL';
  v_first   text;
  v_snap    jsonb;
  v_lessons integer;
  v_words   integer;
  v_id      uuid;
  v_expires timestamptz;
  v_prev    text;
begin
  if p_user is null then
    raise exception 'p_user is required' using errcode = '22004';
  end if;
  select min(level_code) into v_first from public.modules where status = 'PUBLISHED';
  if p_scope is null
     or not (v_all or exists (select 1 from public.modules where level_code = p_scope and status = 'PUBLISHED')) then
    raise exception 'unknown scope' using errcode = '22023';
  end if;

  -- подвійне натискання або дві вкладки — по черзі
  perform pg_advisory_xact_lock(hashtextextended('progress_restart:' || p_user::text, 0));

  -- усі частини запиту бачать дані до видалення
  with
  -- слово рівня: є в його уроках (або має цей рівень і не входить у жоден урок) і не належить пройденому уроку іншого рівня
  words as (
    delete from public.user_progress t
    where t.user_id = p_user
      and (
        v_all
        or (
          (
            exists (select 1 from public.lesson_items li join public.lessons l on l.id = li.lesson_id
                    where li.item_type = 'lexeme' and li.item_id = t.lexeme_id and l.level_code = p_scope)
            or (exists (select 1 from public.lexemes x where x.id = t.lexeme_id and x.cefr = p_scope)
                and not exists (select 1 from public.lesson_items li where li.item_type = 'lexeme' and li.item_id = t.lexeme_id))
          )
          and not exists (
            select 1
            from public.lesson_items li
            join public.lessons l on l.id = li.lesson_id
            join public.lesson_progress lp on lp.lesson_id = l.id and lp.user_id = p_user and lp.status = 'completed'
            where li.item_type = 'lexeme' and li.item_id = t.lexeme_id and l.level_code is distinct from p_scope
          )
        )
      )
    returning t.*
  ),
  lessons as (
    delete from public.lesson_progress t
    where t.user_id = p_user
      and (v_all or exists (select 1 from public.lessons l where l.id = t.lesson_id and l.level_code = p_scope))
    returning t.*
  ),
  reading as (
    delete from public.reading_progress t
    where t.user_id = p_user
      and (v_all or exists (select 1 from public.reading_texts r where r.id = t.text_id and r.cefr = p_scope))
    returning t.*
  ),
  attempts as (
    delete from public.assessment_attempts t
    where t.user_id = p_user
      and (v_all or exists (select 1 from public.assessments a where a.id = t.assessment_id and a.cefr = p_scope))
    returning t.*
  ),
  errors as (
    delete from public.user_errors t where v_all and t.user_id = p_user returning t.*
  ),
  skills as (
    delete from public.skill_progress t where v_all and t.user_id = p_user returning t.*
  )
  select jsonb_build_object(
           'user_progress',       (select coalesce(jsonb_agg(to_jsonb(w)), '[]'::jsonb) from words w),
           'lesson_progress',     (select coalesce(jsonb_agg(to_jsonb(l)), '[]'::jsonb) from lessons l),
           'reading_progress',    (select coalesce(jsonb_agg(to_jsonb(r)), '[]'::jsonb) from reading r),
           'assessment_attempts', (select coalesce(jsonb_agg(to_jsonb(a)), '[]'::jsonb) from attempts a),
           'user_errors',         (select coalesce(jsonb_agg(to_jsonb(e)), '[]'::jsonb) from errors e),
           'skill_progress',      (select coalesce(jsonb_agg(to_jsonb(s)), '[]'::jsonb) from skills s)
         ),
         (select count(*) from lessons where status = 'completed'),
         (select count(*) from words)
    into v_snap, v_lessons, v_words;

  -- нічого прибирати — копію не створюємо
  if not exists (select 1 from jsonb_each(v_snap) e where jsonb_array_length(e.value) > 0) then
    return jsonb_build_object('changed', false, 'lessons', 0, 'words', 0);
  end if;

  select current_level into v_prev from public.profiles where id = p_user;

  insert into public.progress_restarts (user_id, scope, previous_level, lessons_count, words_count, snapshot)
  values (p_user, p_scope, v_prev, v_lessons, v_words, v_snap)
  returning id, expires_at into v_id, v_expires;

  update public.profiles
     set current_level = case when v_all then coalesce(v_first, current_level) else p_scope end,
         updated_at = now()
   where id = p_user;

  return jsonb_build_object('changed', true, 'id', v_id, 'lessons', v_lessons, 'words', v_words, 'expires_at', v_expires);
end;
$$;

-- ---------------------------------------------------------------- повернути попередній прогрес
create or replace function public.undo_progress_restart(p_user uuid)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_row  public.progress_restarts%rowtype;
begin
  if p_user is null then
    raise exception 'p_user is required' using errcode = '22004';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('progress_restart:' || p_user::text, 0));

  select * into v_row
  from public.progress_restarts
  where user_id = p_user and restored_at is null and expires_at > now()
  order by created_at desc, id
  limit 1
  for update;
  if not found then
    return jsonb_build_object('changed', false);
  end if;

  -- контент, який за цей час прибрали з бази, пропускаємо (exists)
  insert into public.user_progress as t
    (id, user_id, repetition_count, ease_factor, interval_days, next_review_date, last_reviewed_at, created_at, lexeme_id, lapses, updated_at)
  select s.id, p_user, s.repetition_count, s.ease_factor, s.interval_days, s.next_review_date, s.last_reviewed_at, s.created_at, s.lexeme_id, s.lapses, now()
  from jsonb_populate_recordset(null::public.user_progress, v_row.snapshot -> 'user_progress') s
  where exists (select 1 from public.lexemes x where x.id = s.lexeme_id)
  on conflict (user_id, lexeme_id) do update
    set repetition_count = excluded.repetition_count, ease_factor = excluded.ease_factor, interval_days = excluded.interval_days,
        next_review_date = excluded.next_review_date, last_reviewed_at = excluded.last_reviewed_at,
        created_at = excluded.created_at, lapses = excluded.lapses, updated_at = now()
    where excluded.interval_days > t.interval_days;

  insert into public.lesson_progress as t (id, user_id, lesson_id, status, started_at, completed_at, updated_at)
  select s.id, p_user, s.lesson_id, s.status, s.started_at, s.completed_at, now()
  from jsonb_populate_recordset(null::public.lesson_progress, v_row.snapshot -> 'lesson_progress') s
  where exists (select 1 from public.lessons l where l.id = s.lesson_id)
  on conflict (user_id, lesson_id) do update
    set status = excluded.status, started_at = excluded.started_at, completed_at = excluded.completed_at, updated_at = now()
    where excluded.status = 'completed';

  insert into public.reading_progress as t (id, user_id, text_id, correct_count, question_count, read_count, completed_at)
  select s.id, p_user, s.text_id, s.correct_count, s.question_count, s.read_count, s.completed_at
  from jsonb_populate_recordset(null::public.reading_progress, v_row.snapshot -> 'reading_progress') s
  where exists (select 1 from public.reading_texts r where r.id = s.text_id)
  on conflict (user_id, text_id) do update
    set correct_count = greatest(t.correct_count, excluded.correct_count), read_count = t.read_count + excluded.read_count;

  insert into public.assessment_attempts
    (id, user_id, assessment_id, started_at, completed_at, answers, score_by_level, skill_profile, estimated_cefr, confidence,
     recommended_start, is_official, created_at, score, passed, area_scores)
  select s.id, p_user, s.assessment_id, s.started_at, s.completed_at, s.answers, s.score_by_level, s.skill_profile, s.estimated_cefr, s.confidence,
         s.recommended_start, s.is_official, s.created_at, s.score, s.passed, s.area_scores
  from jsonb_populate_recordset(null::public.assessment_attempts, v_row.snapshot -> 'assessment_attempts') s
  where exists (select 1 from public.assessments a where a.id = s.assessment_id)
  on conflict (id) do nothing;

  insert into public.user_errors
    (id, user_id, source, conversation_id, situation, original_text, corrected_text, explanation_ua, error_type, resolved_at, created_at,
     correct_streak, review_count, next_review_at, last_reviewed_at, linguistic_error_id)
  select s.id, p_user, s.source, (select c.id from public.ai_conversations c where c.id = s.conversation_id), s.situation, s.original_text,
         s.corrected_text, s.explanation_ua, s.error_type, s.resolved_at, s.created_at, s.correct_streak, s.review_count, s.next_review_at,
         s.last_reviewed_at, (select e.id from public.linguistic_errors e where e.id = s.linguistic_error_id)
  from jsonb_populate_recordset(null::public.user_errors, v_row.snapshot -> 'user_errors') s
  on conflict do nothing;

  insert into public.skill_progress (id, user_id, skill, level_estimate, xp_or_score, updated_at)
  select s.id, p_user, s.skill, s.level_estimate, s.xp_or_score, s.updated_at
  from jsonb_populate_recordset(null::public.skill_progress, v_row.snapshot -> 'skill_progress') s
  on conflict do nothing;

  update public.profiles set current_level = coalesce(v_row.previous_level, current_level), updated_at = now() where id = p_user;
  update public.progress_restarts set restored_at = now(), snapshot = '{}'::jsonb where id = v_row.id;

  return jsonb_build_object('changed', true, 'lessons', v_row.lessons_count, 'words', v_row.words_count);
end;
$$;

-- ---------------------------------------------------------------- чи є що повернути
create or replace function public.progress_restart_info(p_user uuid)
returns jsonb
language plpgsql
set search_path = ''
as $$
begin
  if p_user is null then
    raise exception 'p_user is required' using errcode = '22004';
  end if;
  delete from public.progress_restarts where expires_at <= now();
  return (
    select jsonb_build_object('scope', r.scope, 'lessons', r.lessons_count, 'words', r.words_count,
                              'created_at', r.created_at, 'expires_at', r.expires_at)
    from public.progress_restarts r
    where r.user_id = p_user and r.restored_at is null
    order by r.created_at desc, r.id
    limit 1
  );
end;
$$;

revoke all on function public.restart_progress(uuid, text) from public, anon, authenticated;
revoke all on function public.undo_progress_restart(uuid) from public, anon, authenticated;
revoke all on function public.progress_restart_info(uuid) from public, anon, authenticated;
grant execute on function public.restart_progress(uuid, text) to service_role;
grant execute on function public.undo_progress_restart(uuid) to service_role;
grant execute on function public.progress_restart_info(uuid) to service_role;
