-- =====================================================================
-- M37 · Довгий текст у «Письмі»: відповідь до 1500 знаків (§57, §123) · 2026-12-23
-- Ідемпотентна. Даних не змінює: межа лише ширша, усі наявні спроби (≤ 1000 знаків) їй відповідають.
--
--   * writing_attempts.text: 1–1000 → 1–1500 знаків (150 слів хорватською — близько 850–1000 знаків, решта — запас).
--   * mediation_attempts — без змін (1–1000).
--   * exercises.task: необов'язкове поле "long" — опис у коментарі колонки, перевіряє lib/writing.ts.
-- =====================================================================

alter table public.writing_attempts drop constraint if exists writing_attempts_text_check;
alter table public.writing_attempts add constraint writing_attempts_text_check check (length(text) between 1 and 1500);

comment on column public.exercises.task is
  'write_message / mediation: {situation_ua, source_hr?, friend_ua?, direction?: hr_ua | ua_hr, '
  'points: [{ua, keys: [["stem", …], …]}], hints: [hr], models: [text], '
  'long?: {min_words, max_words, checklist?: [ua]} — лише write_message} — lib/writing.ts. '
  'listening_dialogue: {kind, situation_ua, script: [{speaker?, hr, ua}], questions: [{q_ua, options, correct} | '
  '{q_ua, answer_text, accept}], max_plays?} — lib/listening.ts';
