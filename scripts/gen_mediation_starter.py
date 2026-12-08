#!/usr/bin/env python3
"""Переказ hr → ua: свій початок відповіді в полі (task.starter_ua) · 2026-12-08.

Без поля застосунок підставляє «Там написано, що » — це підходить для вивісок, оголошень, етикеток.
Для листів, повідомлень і живої мови — свій початок: «Вона пише, що », «Кажуть, що », «Оголосили, що ».
Хорватський текст, зразки, пункти й ключі — без змін.

Вихід: supabase/data_fixes/20261208_mediation_starter.sql
Тест:  supabase/tests/mediation_starter.test.sql
Запуск: python3 scripts/gen_mediation_starter.py
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'supabase' / 'data_fixes' / '20261208_mediation_starter.sql'
NOTE = 'mediation_starter 2026-12-08: свій початок відповіді'

# id вправи (переказ hr_ua) → початок відповіді
STARTERS: dict[str, str] = {
    '06a9df00-9e96-5102-9e3c-f762099763e4': 'Вона питає, ',
    '07d8376a-68e6-58b3-ac55-e802fda3d068': 'Кажуть, що ',
    '0b580f49-e5b5-5f22-9a9d-adb4ba6c9625': 'Пишуть, що ',
    '131511db-a192-5d11-9e33-1bb7f82e730a': 'Пишуть, що ',
    '145008fc-2128-5005-8031-7a489a56798e': 'Пишуть, що ',
    '17bb2967-0ed6-5b3d-b14f-4be3981369fa': 'Він пише, що ',
    '26caf34d-a6c3-5eb3-9889-15cf23c6a70e': 'Вона каже, що ',
    '30998a4e-b71c-59bc-94dc-5adc29871f54': 'Пишуть, що ',
    '3d98721e-44fe-5cd9-90c8-728e26c9bbc7': 'Вона пише, що ',
    '3d9adc49-0b85-5628-9e05-3f33f098ca82': 'Автовідповідач каже, що ',
    '4206fdc3-9fc7-54ec-8b6f-f063fe98f832': 'Пишуть, що ',
    '4209f93d-3fe5-5e80-9630-64b4170d5eb0': 'Лікар сказав, що ',
    '46074d2f-6bb7-5f59-af22-2a9ae1f152ad': 'Вона каже, що ',
    '50bcad89-1636-535e-9f5f-d5f9d34c8fb7': 'Секретарка каже, що ',
    '5ba3e778-875b-583e-83b3-91ba7d101ef3': 'Пишуть, що ',
    '5c19d67b-b9de-5cb9-8313-52375ac07459': 'Офіціант каже: ',
    '65d48f16-28b9-5bd7-9d40-f5c9742c183f': 'Пишуть, що ',
    '66ab08a8-1655-5234-af02-f145024615de': 'Телефон пише, що ',
    '712b457d-a85f-56eb-8a33-13b1c2170021': 'Пишуть, що ',
    '7134c896-86cd-5132-83ab-7b6bee28ded4': 'Пишуть, що ',
    '776ecce6-fd6d-55f4-afa4-6ee40c689b21': 'Пишуть, що ',
    '7f180082-98ed-540e-b50c-7a2c46630b71': 'Пишуть, що ',
    '8452572a-0cbf-55bc-9e26-9d409b81a2b5': 'Вона пише, що ',
    '8893561e-2286-50c0-be7f-30db48537456': 'Вона пише, що ',
    '88c94fe6-6556-55c0-a4fa-8299efe269e9': 'Тобі сказали, що ',
    '9306b2ec-b99b-5e5c-aa8f-694b5891376b': 'Вона пише, що ',
    '93cb533b-4994-5819-b94c-5b0ec7e58649': 'Кажуть, що ',
    '949a8887-0330-5c95-be3a-7413680dd0e1': 'Вона пише, що ',
    '9e3c2463-1b1a-59ee-9671-a695419e64ce': 'Оголосили, що ',
    '9e9a6bf5-1a23-5078-9625-2c5d3dbacaa5': 'Кажуть, що ',
    'a127cd2d-a5ad-5207-86a4-e6965b197c13': 'Лікар написав, що ',
    'a5dfea66-55f7-5b31-a312-a55bd236e7e9': 'Вона каже, що ',
    'a7612467-eae7-5b3b-9819-b675d14976b0': 'Вона каже, що ',
    'a8c4e4fa-ab3f-5fe8-9fcc-d46ff425a688': 'Пишуть, що ',
    'ab37609d-cf38-5368-8f60-83bd29321c0a': 'Вони кажуть, що ',
    'ade239b5-e95e-56fc-9af5-80dc3c23b397': 'Вчителька пише, що ',
    'af2fcb5e-cef2-55dd-8ea5-a9d52f64abf7': 'Продавець каже, що ',
    'b3df27fc-f720-535d-afa7-b2e9e5e9f771': 'Вона пише, що ',
    'b5bd3473-8151-5f34-8ad8-dca5d7778547': 'Оголошують, що ',
    'c46cf143-ced3-5282-b33a-5031e20e860f': 'Вона пише, що ',
    'c600d9fd-c987-52a1-b484-3e38ee513d3e': 'Шеф пише, що ',
    'c606340d-ef0e-5544-bc91-75ffbd51bc21': 'Соцмережа пише, що ',
    'c9db7dd1-ee0c-5235-b098-8a9d09daa7fa': 'Вона пише, що ',
    'cfb30d4d-fe07-54c5-ad44-457a49897477': 'Пишуть, що ',
    'd61bdfbe-e235-5ac1-a261-ba635ac8d443': 'Кажуть, що ',
    'd6fad3a4-687e-54e2-ac82-02ae8d0cc73d': 'Оператор пише, що ',
    'dea8498a-0948-53f9-8d7a-4dc0431718a8': 'Продавчиня каже, що ',
    'e2042a49-a7d2-5045-a4da-21e80d5e1e41': 'Вона каже, що ',
    'e634d559-36a8-5e55-a8c4-b9b1709f40bf': 'Вона каже, що ',
    'e7ded340-8267-5cfe-af82-1705ecf143d6': 'Кажуть, що ',
    'e8bdbe7f-a97e-5588-a128-9d946963ff21': 'Пишуть, що ',
    'fa1df667-7d53-5cad-831c-3b46f938e3a9': 'Оголосили, що ',
}

UUID = re.compile(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
# Початок — коротка українська фраза, що закінчується на «що », «, » або «: »
FORM = re.compile(r'^[А-ЯІЇЄҐ][а-яіїєґʼ’ ]{1,40}(, що |, |: )$')


def check() -> list[str]:
    errs = []
    for eid, st in STARTERS.items():
        if not UUID.match(eid):
            errs.append(f'{eid}: не UUID')
        if not FORM.match(st):
            errs.append(f'{eid}: початок «{st}» не за формою')
        if st == 'Там написано, що ':
            errs.append(f'{eid}: це і так типовий початок')
    return errs


def build() -> str:
    rows = [{'id': k, 's': v} for k, v in sorted(STARTERS.items())]
    data = json.dumps(rows, ensure_ascii=False, indent=0).replace('\n', '\n    ')
    n = len(rows)
    return f"""-- =====================================================================
-- Переказ hr → ua: свій початок відповіді в полі (task.starter_ua) · 2026-12-08
-- Генератор: scripts/gen_mediation_starter.py (файл не правити вручну).
--
-- {n} опублікованих вправ переказу хорватського тексту українською — листи, повідомлення, жива мова:
-- task.starter_ua = «Вона пише, що » / «Кажуть, що » / «Оголосили, що »… Без поля застосунок
-- підставляє «Там написано, що » (вивіски, оголошення). Решта task — без змін.
-- Стара версія — content_versions, запис — content_reviews. Повторний запуск нічого не змінює.
-- Тест: supabase/tests/mediation_starter.test.sql → «ALL TESTS PASSED».
-- =====================================================================
do $mstart$
declare
  c_note constant text := '{NOTE}';
  r record;
  v_old text;
  v_changed int := 0;
  v_missing int := 0;
begin
  for r in select * from jsonb_to_recordset($json$
    {data}
  $json$::jsonb) as x(id uuid, s text)
  loop
    select e.task ->> 'starter_ua' into v_old from public.exercises e
      where e.id = r.id and e.exercise_type = 'mediation' and e.status = 'PUBLISHED' and e.task ->> 'direction' = 'hr_ua';
    if not found then
      v_missing := v_missing + 1;
      raise notice 'немає опублікованої вправи переказу hr_ua %', r.id;
      continue;
    end if;
    if v_old is not distinct from r.s then continue; end if;

    insert into public.content_versions (entity_type, entity_id, version, payload, change_reason)
    select 'exercise', e.id, coalesce((select max(version) from public.content_versions where entity_type = 'exercise' and entity_id = e.id), 0) + 1,
           to_jsonb(e), c_note || ' — стара версія'
    from public.exercises e where e.id = r.id;

    update public.exercises e set task = e.task || jsonb_build_object('starter_ua', r.s) where e.id = r.id;

    insert into public.content_reviews (entity_type, entity_id, from_status, to_status, verdict, reviewer_kind, findings, notes)
    values ('exercise', r.id, 'PUBLISHED', 'PUBLISHED', 'approved', 'ai',
            jsonb_build_array(jsonb_build_object('reason', 'лист чи жива мова, а не вивіска', 'starter_old', coalesce(v_old, 'Там написано, що '), 'starter_new', r.s)),
            c_note);
    v_changed := v_changed + 1;
  end loop;
  raise notice 'mediation_starter: змінено вправ — %, не знайдено — %', v_changed, v_missing;
end $mstart$;

-- ---------------------------------------------------------------- самоперевірка
do $check$
declare n int;
begin
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and task ? 'starter_ua' and task ->> 'direction' <> 'hr_ua';
  if n <> 0 then raise exception 'starter_ua у вправі не hr_ua: %', n; end if;
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and task ? 'starter_ua'
      and task ->> 'starter_ua' !~ '^[А-ЯІЇЄҐ][а-яіїєґʼ’ ]{{1,40}}(, що |, |: )$';
  if n <> 0 then raise exception 'starter_ua не за формою: %', n; end if;
  select count(*) into n from public.exercises
    where exercise_type = 'mediation' and status = 'PUBLISHED' and task ? 'starter_ua';
  raise notice 'Готово: 20261208_mediation_starter.sql — свій початок відповіді у % вправах переказу', n;
end $check$;
"""


def main() -> int:
    errs = check()
    if errs:
        print('\n'.join(errs), file=sys.stderr)
        return 1
    OUT.write_text(build(), encoding='utf-8')
    print(f'{OUT.relative_to(ROOT)}: {len(STARTERS)} вправ')
    return 0


if __name__ == '__main__':
    sys.exit(main())
